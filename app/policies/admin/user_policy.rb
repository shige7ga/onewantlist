module Admin
  class UserPolicy < ApplicationPolicy
    def index?
      user&.admin? == true
    end

    def update_role?
      user&.admin? == true && !record.admin?
    end
  end
end
