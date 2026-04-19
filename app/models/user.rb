class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  belongs_to :department, optional: true
  belongs_to :manager, class_name: "User", optional: true, foreign_key: :manager_id
  has_many :direct_reports, class_name: "User", foreign_key: :manager_id, dependent: :nullify
  has_many :time_off_requests, dependent: :destroy
  has_many :approvals, foreign_key: :approver_id, dependent: :destroy

  enum :role, { employee: 0, manager: 1, admin: 2 }

  validates :first_name, :last_name, presence: true
  validates :role, presence: true

  def full_name
    "#{first_name} #{last_name}"
  end

  def on_vacation_during?(start_date, end_date)
    time_off_requests.approved.where("start_date <= ? AND end_date >= ?", end_date, start_date).exists?
  end
end
