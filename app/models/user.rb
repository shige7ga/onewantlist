class User < ApplicationRecord
  has_one :user_status, as: :owner, dependent: :destroy
  has_many :wants, as: :owner, dependent: :destroy
  has_one :memo, dependent: :destroy

  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum :role, {
    general: 0,
    tester: 1,
    admin: 2
  }

  # 利用制限を適用するか?
  def usage_limits_enabled?
    !tester?
  end

  # nameの空白を削除する or 空白文字等の場合にnilを返す
  normalizes :name, with: ->(name) { name.strip.presence }
  validates :name, length: { maximum: 40 }, allow_nil: true
end
