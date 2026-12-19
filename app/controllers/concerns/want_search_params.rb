module WantSearchParams
  extend ActiveSupport::Concern

  private

  def search_params
    return {} unless params[:q].present?

    params.require(:q).permit(
      :status_eq,
      :due_date_gteq,
      :due_date_lteq
    ).to_h
  end

  def search_errors(search)
    errors = []

    status = search["status_eq"]

    if status.present? && !Want.statuses.values.map(&:to_s).include?(status)
      errors << "ステータスの指定が不正です"
    end

    dates = {}

    {
      "due_date_gteq" => "開始日",
      "due_date_lteq" => "終了日"
    }.each do |key, label|
      next if search[key].blank?

      begin
        dates[key] = Date.iso8601(search[key])
      rescue Date::Error, ArgumentError
        errors << "#{label}に正しい日付を指定してください"
      end
    end

    from = dates["due_date_gteq"]
    to = dates["due_date_lteq"]

    if from && to && from > to
      errors << "終了日は開始日以降に設定してください"
    end

    errors
  end
end
