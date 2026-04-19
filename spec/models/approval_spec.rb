require "rails_helper"

RSpec.describe Approval, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:time_off_request) }
    it { is_expected.to belong_to(:approver).class_name("User") }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:step) }
  end

  describe "enums" do
    it { is_expected.to define_enum_for(:step).with_values(manager: 0, admin: 1) }
  end
end
