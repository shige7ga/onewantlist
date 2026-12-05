class UserPolicy < ApplicationPolicy
  def update?
    user.present? && user == record && !user.tester?
  end

  def destroy?
    update?
  end
end
