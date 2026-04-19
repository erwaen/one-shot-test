class TimeOffMailer < ApplicationMailer
  def request_submitted(time_off_request)
    @request = time_off_request
    @user = @request.user
    mail(to: @user.email, subject: "Time-off request submitted")
  end

  def approved(time_off_request)
    @request = time_off_request
    @user = @request.user
    mail(to: @user.email, subject: "Time-off request approved")
  end

  def denied(time_off_request)
    @request = time_off_request
    @user = @request.user
    mail(to: @user.email, subject: "Time-off request denied")
  end

  def cancelled(time_off_request)
    @request = time_off_request
    @user = @request.user
    mail(to: @user.email, subject: "Time-off request cancelled")
  end

  def admin_needed(time_off_request)
    @request = time_off_request
    @admins = User.admin
    mail(to: @admins.pluck(:email), subject: "Admin approval needed for time-off request")
  end

  def manager_approved(time_off_request)
    @request = time_off_request
    @user = @request.user
    mail(to: @user.email, subject: "Time-off request approved by manager — awaiting admin approval")
  end
end
