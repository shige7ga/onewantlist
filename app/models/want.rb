class Want < ApplicationRecord
  belongs_to :owner, polymorphic: true

  validates :content, presence: true, length: { maximum: 400 }
  validates :status, presence: true

  normalizes :content, with: ->(value) { value.strip.presence }

  enum :status, {
    not_started: 0,
    in_progress: 1,
    completed: 2
  }, validate: true

  def self.ransackable_attributes(auth_object = nil)
    %w[status due_date]
  end

  def self.ransackable_associations(auth_object = nil)
    []
  end

  validate :due_date_format

  def due_date=(value)
    @invalid_due_date_input = invalid_due_date_value?(value)
    super
  end

  private

  def due_date_format
    if @invalid_due_date_input
      errors.add(:due_date, "は正しい日付を指定してください")
    end
  end

  def invalid_due_date_value?(value)
    # 期限未設定を許可
    return false if value.nil? || (value.is_a?(String) && value.blank?)

    # Rubyの日付・時刻オブジェクトを許可
    return false if value.is_a?(Date) ||
                    value.is_a?(Time) ||
                    value.is_a?(ActiveSupport::TimeWithZone)

    return true unless value.is_a?(String)

    # 日付入力フォームの YYYY-MM-DD 形式に限定
    return true unless value.match?(/\A\d{4}-\d{2}-\d{2}\z/)

    Date.iso8601(value)
    false
  rescue Date::Error
    true
  end
end
