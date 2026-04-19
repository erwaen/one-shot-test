class CancellationService
  def self.call(time_off_request:, user:)
    new(time_off_request: time_off_request, user: user).call
  end

  def initialize(time_off_request:, user:)
    @request = time_off_request
    @user = user
  end

  def call
    unless @request.cancellable_by_employee?
      return { success: false, record: @request,
               errors: [ "Cannot cancel: request is within 10 days of start date or not in a cancellable state" ] }
    end

    @request.status = :cancelled

    if @request.save(validate: false)
      NotificationJob.perform_later("cancelled", @request.id)
      { success: true, record: @request, errors: [] }
    else
      { success: false, record: @request, errors: @request.errors.full_messages }
    end
  end
end
