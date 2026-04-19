class ApprovalPolicy < ApplicationPolicy
  def create?
    return false if record.time_off_request.user == user
    return true if user.admin?
    return false unless user.manager?

    record.time_off_request.user.manager_id == user.id
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.all
    end
  end
end
