class Approval < ApplicationRecord
  belongs_to :time_off_request
  belongs_to :approver, class_name: "User"

  enum :step, { manager: 0, admin: 1 }

  validates :step, presence: true
end
