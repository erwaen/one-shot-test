FactoryBot.define do
  factory :approval do
    association :time_off_request
    association :approver, factory: :user
    step { :manager }
    notes { nil }
  end
end
