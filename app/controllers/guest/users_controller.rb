class Guest::UsersController < ApplicationController
  include WantSearchParams

  before_action :set_guest

  def show
    @user_status = @current_guest.user_status

    @search_params = search_params
    @search_errors = search_errors(@search_params)

    if @search_errors.any?
      @q = @current_guest.wants.ransack({})
      @wants = @current_guest.wants.none
    else
      @q = @current_guest.wants.ransack(@search_params)
      @wants = @q.result.order(created_at: :desc)
    end

    @show_search_result_count = @search_errors.empty? && @search_params.values.any?(&:present?)
    @wants_count = @wants.count

    @total_wants_count = @current_guest.wants.count
    @completed_wants_count = @current_guest.wants.completed.count

    @guest_limit_modal_type = session.delete(:guest_limit_modal_type)
  end

  private

  def set_guest
    @current_guest = ensure_guest
  end
end
