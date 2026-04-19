class ApprovalService
  class NotAuthorizedError < StandardError; end

  def self.call(time_off_request:, approver:, notes: nil)
    new(time_off_request: time_off_request, approver: approver, notes: notes).call
  end

  def initialize(time_off_request:, approver:, notes: nil)
    @request = time_off_request
    @approver = approver
    @notes = notes
  end

  def call
    guard_self_approval!

    if short_request?
      handle_single_step
    else
      handle_two_step
    end
  rescue NotAuthorizedError => e
    { success: false, record: @request, errors: [ e.message ] }
  end

  private

  def guard_self_approval!
    if @request.user_id == @approver.id
      raise NotAuthorizedError, "You cannot approve your own request"
    end
  end

  def short_request?
    @request.business_days <= 5
  end

  def handle_single_step
    unless @approver.manager? || @approver.admin?
      return { success: false, record: @request, errors: [ "Not authorized to approve" ] }
    end

    if @approver.manager? && !direct_report?
      return { success: false, record: @request, errors: [ "Not authorized to approve this request" ] }
    end

    approval = @request.approvals.build(approver: @approver, step: :manager, notes: @notes)
    @request.status = :approved

    if approval.save && @request.save
      NotificationJob.perform_later("approved", @request.id)
      { success: true, record: @request, errors: [] }
    else
      { success: false, record: @request, errors: @request.errors.full_messages + approval.errors.full_messages }
    end
  end

  def handle_two_step
    if @request.pending?
      handle_manager_step
    elsif @request.manager_approved?
      handle_admin_step
    else
      { success: false, record: @request, errors: [ "Request is not in an approvable state" ] }
    end
  end

  def handle_manager_step
    unless @approver.manager? || @approver.admin?
      return { success: false, record: @request, errors: [ "Not authorized to approve" ] }
    end

    manager = @request.user.manager

    # Escalate if manager is on vacation during the requested dates
    if manager&.on_vacation_during?(@request.start_date, @request.end_date)
      return handle_escalation_to_admin
    end

    if @approver.manager? && !direct_report?
      return { success: false, record: @request, errors: [ "Not authorized to approve this request" ] }
    end

    if @approver.admin?
      # Admin can approve both steps at once or just the first step
      approval = @request.approvals.build(approver: @approver, step: :manager, notes: @notes)
      @request.status = :manager_approved
    else
      approval = @request.approvals.build(approver: @approver, step: :manager, notes: @notes)
      @request.status = :manager_approved
    end

    if approval.save && @request.save
      NotificationJob.perform_later("manager_approved", @request.id)
      { success: true, record: @request, errors: [] }
    else
      { success: false, record: @request, errors: @request.errors.full_messages + approval.errors.full_messages }
    end
  end

  def handle_admin_step
    unless @approver.admin?
      return { success: false, record: @request, errors: [ "Only an admin can perform final approval" ] }
    end

    approval = @request.approvals.build(approver: @approver, step: :admin, notes: @notes)
    @request.status = :approved

    if approval.save && @request.save
      NotificationJob.perform_later("approved", @request.id)
      { success: true, record: @request, errors: [] }
    else
      { success: false, record: @request, errors: @request.errors.full_messages + approval.errors.full_messages }
    end
  end

  def handle_escalation_to_admin
    unless @approver.admin?
      # Enqueue a notification for admins and return success-ish to indicate escalation
      NotificationJob.perform_later("admin_needed", @request.id)
      return { success: false, record: @request, errors: [ "Manager is on vacation — escalated to admin" ] }
    end

    # Admin approves with escalation note
    escalation_notes = "Manager on vacation during requested dates — escalated to admin"
    approval = @request.approvals.build(approver: @approver, step: :admin,
                                        notes: [ @notes, escalation_notes ].compact.join("; "))
    @request.status = :approved

    if approval.save && @request.save
      NotificationJob.perform_later("approved", @request.id)
      { success: true, record: @request, errors: [] }
    else
      { success: false, record: @request, errors: @request.errors.full_messages + approval.errors.full_messages }
    end
  end

  def direct_report?
    @request.user.manager_id == @approver.id
  end
end
