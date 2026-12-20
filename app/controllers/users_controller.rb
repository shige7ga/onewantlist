class UsersController < ApplicationController
  include WantSearchParams

  before_action :authenticate_user!

  def show
    @user = current_user
    @user_status = @user.user_status

    @search_params = search_params
    @search_errors = search_errors(@search_params)

    if @search_errors.any?
      @q = @user.wants.ransack({})
      @wants = @user.wants.none
    else
      @q = @user.wants.ransack(@search_params)
      @wants = @q.result.order(created_at: :desc, id: :desc)
    end

    @wants = @wants.page(params[:page]).per(10)
    @show_search_result_count = @search_errors.empty? && @search_params.values.any?(&:present?)
    @wants_count = @wants.total_count

    @total_wants_count = @user.wants.count
    @completed_wants_count = @user.wants.completed.count
  end
end
