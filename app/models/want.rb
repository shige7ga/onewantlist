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
end
