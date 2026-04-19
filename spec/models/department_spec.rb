require "rails_helper"

RSpec.describe Department, type: :model do
  subject { build(:department) }

  describe "associations" do
    it { is_expected.to have_many(:users).dependent(:nullify) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_uniqueness_of(:name) }
  end
end
