module Admin
  class UsersController < BaseController
    ALLOW_ROLES = %w[general tester].freeze

    def index
      authorize [ :admin, User ], :index?

      @users = User.order(created_at: :desc, id: :desc)
    end

    def update_role
      @user = User.find(params[:id])
      authorize [ :admin, @user ], :update_role?

      role = params.require(:user).permit(:role)[:role]

      # admin権限への変更を防ぐため
      unless ALLOW_ROLES.include?(role)
        redirect_to admin_users_path,
                    alert: "選択できない権限です",
                    status: :see_other
        return
      end

      if @user.update(role: role)
        redirect_to admin_users_path,
                    notice: "ユーザー権限を変更しました",
                    status: :see_other
      else
        redirect_to admin_users_path,
                    notice: "権限を変更できませんでした",
                    status: :see_other
      end
    end
  end
end
