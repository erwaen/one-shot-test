require "rails_helper"

RSpec.describe User, type: :model do
  subject { build(:user) }

  describe "associations" do
    it { is_expected.to belong_to(:department).optional }
    it { is_expected.to belong_to(:manager).optional }
    it { is_expected.to have_many(:direct_reports) }
    it { is_expected.to have_many(:time_off_requests) }
    it { is_expected.to have_many(:approvals) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:first_name) }
    it { is_expected.to validate_presence_of(:last_name) }
  end

  describe "enums" do
    it { is_expected.to define_enum_for(:role).with_values(employee: 0, manager: 1, admin: 2) }
  end

  describe "#full_name" do
    it "returns first and last name" do
      user = build(:user, first_name: "John", last_name: "Doe")
      expect(user.full_name).to eq("John Doe")
    end
  end

  describe "#on_vacation_during?" do
    let(:user) { create(:user) }
    let(:vacation_type) { create(:vacation_type) }

    it "returns true when user has approved request overlapping dates" do
      create(:time_off_request, user: user, time_off_type: vacation_type,
             start_date: Date.today + 5, end_date: Date.today + 10,
             status: :approved)
      expect(user.on_vacation_during?(Date.today + 7, Date.today + 12)).to be true
    end

    it "returns false when no approved requests overlap" do
      expect(user.on_vacation_during?(Date.today + 7, Date.today + 12)).to be false
    end
  end
end
