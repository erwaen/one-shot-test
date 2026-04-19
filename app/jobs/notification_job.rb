class NotificationJob < ApplicationJob
  queue_as :default

  def perform(event, time_off_request_id)
    request = TimeOffRequest.find(time_off_request_id)
    case event
    when "request_submitted"
      TimeOffMailer.request_submitted(request).deliver_now
    when "approved"
      TimeOffMailer.approved(request).deliver_now
    when "denied"
      TimeOffMailer.denied(request).deliver_now
    when "cancelled"
      TimeOffMailer.cancelled(request).deliver_now
    when "admin_needed"
      TimeOffMailer.admin_needed(request).deliver_now
    when "manager_approved"
      TimeOffMailer.manager_approved(request).deliver_now
    end
  end
end
