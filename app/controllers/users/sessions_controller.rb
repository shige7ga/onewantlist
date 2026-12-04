# frozen_string_literal: true

class Users::SessionsController < Devise::SessionsController
  # before_action :configure_sign_in_params, only: [ :create ]

  # GET /resource/sign_in
  # def new
  #   super
  # end

  # POST /resource/sign_in
  def create
    super do |resource|
      next unless resource.tester?

      add_status_events(
        resource.user_status.record_daily_login!(login_success: true)
      )
    end
  end

  # DELETE /resource/sign_out
  # def destroy
  #   super
  # end

  protected

  # If you have extra params to permit, append them to the sanitizer.
  # def configure_sign_in_params
  #   devise_parameter_sanitizer.permit(:sign_in, keys: [:attribute])
  # end

  # sign in後のredirect先を指定するメソッドを追加
  def after_sign_in_path_for(resource)
    resource.admin? ? admin_root_path : mypage_path
  end

  # sign out後のredirect先を指定するメソッドを追加
  def after_sign_out_path_for(resource_or_scope)
    new_user_session_path
  end
end
