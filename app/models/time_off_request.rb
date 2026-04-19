class TimeOffRequest < ApplicationRecord
  belongs_to :user
  belongs_to :time_off_type
  has_many :approvals, dependent: :destroy

  enum :status, { pending: 0, approved: 1, denied: 2, manager_approved: 3, cancelled: 4 }

  BLOCKING_STATUSES = %w[pending approved manager_approved].freeze

  validates :start_date, :end_date, :time_off_type, presence: true
  validates :business_days, numericality: { greater_than: 0 }, allow_nil: true

  before_validation :compute_business_days

  validate :start_date_not_in_past, if: :validate_dates?
  validate :end_date_after_start_date
  validate :no_overlapping_requests, if: :validate_dates?
  validate :within_annual_cap, if: :validate_cap?

  scope :blocking, -> { where(status: BLOCKING_STATUSES) }
  scope :for_year, ->(year) { where("EXTRACT(year FROM start_date) = ?", year) }
  scope :vacation_type, -> { joins(:time_off_type).where(time_off_types: { name: "Vacation" }) }

  def cancellable_by_employee?
    return true if pending?

    approved? && (start_date - Date.today) >= 10
  end

  private

  def compute_business_days
    return unless start_date && end_date && end_date >= start_date

    count = 0
    (start_date..end_date).each do |d|
      count += 1 if d.wday.between?(1, 5)
    end
    self.business_days = count
  end

  def validate_dates?
    pending? || new_record?
  end

  def validate_cap?
    (new_record? || start_date_changed? || end_date_changed?) &&
      time_off_type&.name == "Vacation"
  end

  def start_date_not_in_past
    return unless start_date

    errors.add(:start_date, "cannot be in the past") if start_date < Date.today
  end

  def end_date_after_start_date
    return unless start_date && end_date

    errors.add(:end_date, "must be after start date") if end_date < start_date
  end

  def no_overlapping_requests
    return unless start_date && end_date && user

    overlapping = user.time_off_requests
      .where(status: BLOCKING_STATUSES)
      .where("start_date <= ? AND end_date >= ?", end_date, start_date)
      .where.not(id: id)
    if overlapping.exists?
      errors.add(:base, "overlaps with existing request ##{overlapping.first.id}")
    end
  end

  def within_annual_cap
    return unless business_days && user

    year = start_date.year
    used = user.time_off_requests
      .joins(:time_off_type)
      .where(time_off_types: { name: "Vacation" })
      .where(status: BLOCKING_STATUSES)
      .where("EXTRACT(year FROM start_date) = ?", year)
      .where.not(id: id)
      .sum(:business_days)
    remaining = user.vacation_days_per_year - used
    if business_days > remaining
      errors.add(:base, "exceeds annual vacation cap — #{remaining} days remaining")
    end
  end
end
