class TimeOffRequestPolicy < ApplicationPolicy
  def index?
    user.present?
  end

  def show?
    user.admin? || record.user == user || record.user.manager_id == user.id
  end

  def create?
    user.present?
  end

  def update?
    user.admin? || (record.user == user && record.pending?)
  end

  def destroy?
    user.admin?
  end

  def approve?
    return false if record.user == user
    return true if user.admin?
    return false unless user.manager?

    record.user.manager_id == user.id
  end

  def deny?
    approve?
  end

  def cancel?
    record.user == user && record.cancellable_by_employee?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.admin?
        scope.all
      elsif user.manager?
        scope.joins(:user).where(users: { id: user.id }).or(
          scope.joins(:user).where(users: { manager_id: user.id })
        )
      else
        scope.where(user: user)
      end
    end
  end
end
