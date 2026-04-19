require "rails_helper"

RSpec.describe TimeOffType, type: :model do
  subject { build(:time_off_type) }

  describe "associations" do
    it { is_expected.to have_many(:time_off_requests) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_uniqueness_of(:name) }
  end
end
