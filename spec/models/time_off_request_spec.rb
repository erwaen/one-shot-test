require "rails_helper"

RSpec.describe TimeOffRequest, type: :model do
  let(:vacation_type) { create(:vacation_type) }
  let(:user) { create(:user) }

  subject { build(:time_off_request, user: user, time_off_type: vacation_type) }

  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:time_off_type) }
    it { is_expected.to have_many(:approvals).dependent(:destroy) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:start_date) }
    it { is_expected.to validate_presence_of(:end_date) }
    it { is_expected.to validate_presence_of(:time_off_type) }
  end

  describe "enums" do
    it do
      is_expected.to define_enum_for(:status).with_values(
        pending: 0, approved: 1, denied: 2, manager_approved: 3, cancelled: 4
      )
    end
  end

  describe "#compute_business_days" do
    it "computes business days between start and end date" do
      req = build(:time_off_request,
                  start_date: Date.new(2026, 4, 21), # Tuesday
                  end_date: Date.new(2026, 4, 25))   # Saturday
      req.valid?
      expect(req.business_days).to eq(4) # Tue-Fri
    end

    it "skips weekends" do
      req = build(:time_off_request,
                  start_date: Date.new(2026, 4, 20), # Monday
                  end_date: Date.new(2026, 4, 24))   # Friday
      req.valid?
      expect(req.business_days).to eq(5)
    end
  end

  describe "start_date_not_in_past" do
    it "is invalid when start_date is in the past" do
      req = build(:time_off_request, user: user, start_date: Date.today - 1, end_date: Date.today + 1)
      expect(req).not_to be_valid
      expect(req.errors[:start_date]).to include("cannot be in the past")
    end

    it "is valid when start_date is today" do
      req = build(:time_off_request, user: user, start_date: Date.today, end_date: Date.today + 1)
      expect(req).to be_valid
    end
  end

  describe "end_date_after_start_date" do
    it "is invalid when end_date is before start_date" do
      req = build(:time_off_request, user: user, start_date: Date.today + 5, end_date: Date.today + 3)
      expect(req).not_to be_valid
      expect(req.errors[:end_date]).to include("must be after start date")
    end
  end

  describe "no_overlapping_requests" do
    it "is invalid when another pending request overlaps" do
      existing = create(:time_off_request, user: user, time_off_type: vacation_type,
                        start_date: Date.today + 5, end_date: Date.today + 10)
      overlap = build(:time_off_request, user: user, time_off_type: vacation_type,
                      start_date: Date.today + 8, end_date: Date.today + 15)
      expect(overlap).not_to be_valid
      expect(overlap.errors[:base].first).to include("overlaps with existing request ##{existing.id}")
    end

    it "is valid for non-overlapping requests" do
      create(:time_off_request, user: user, time_off_type: vacation_type,
             start_date: Date.today + 5, end_date: Date.today + 7)
      non_overlap = build(:time_off_request, user: user, time_off_type: vacation_type,
                          start_date: Date.today + 10, end_date: Date.today + 12)
      expect(non_overlap).to be_valid
    end

    it "does not block overlap from denied requests" do
      create(:time_off_request, user: user, time_off_type: vacation_type,
             start_date: Date.today + 5, end_date: Date.today + 10, status: :denied)
      overlap = build(:time_off_request, user: user, time_off_type: vacation_type,
                      start_date: Date.today + 8, end_date: Date.today + 15)
      expect(overlap).to be_valid
    end
  end

  describe "within_annual_cap" do
    it "is invalid when vacation days exceed annual cap" do
      user.update!(vacation_days_per_year: 5)
      # 10 business days already used — skip validation to force the record
      existing = build(:time_off_request, user: user, time_off_type: vacation_type,
                       start_date: Date.today + 2, end_date: Date.today + 15,
                       status: :approved, business_days: 10)
      existing.save!(validate: false)
      req = build(:time_off_request, user: user, time_off_type: vacation_type,
                  start_date: Date.today + 20, end_date: Date.today + 22)
      req.valid?
      expect(req).not_to be_valid
      expect(req.errors[:base].first).to include("exceeds annual vacation cap")
    end
  end

  describe "#cancellable_by_employee?" do
    it "returns true for pending request" do
      req = build(:time_off_request, status: :pending)
      expect(req.cancellable_by_employee?).to be true
    end

    it "returns true for approved request with start >= 10 days away" do
      req = build(:time_off_request, status: :approved, start_date: Date.today + 10, end_date: Date.today + 12)
      expect(req.cancellable_by_employee?).to be true
    end

    it "returns false for approved request with start < 10 days away" do
      req = build(:time_off_request, status: :approved, start_date: Date.today + 5, end_date: Date.today + 7)
      expect(req.cancellable_by_employee?).to be false
    end
  end
end
