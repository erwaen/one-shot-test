module ApplicationHelper
  def status_badge_class(status)
    case status.to_s
    when "approved" then "bg-success"
    when "denied" then "bg-danger"
    when "pending" then "bg-warning text-dark"
    when "manager_approved" then "bg-info"
    when "cancelled" then "bg-secondary"
    else "bg-secondary"
    end
  end
end
