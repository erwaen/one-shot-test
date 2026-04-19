FactoryBot.define do
  factory :time_off_request do
    association :user
    association :time_off_type
    start_date { Date.today + 7 }
    end_date { Date.today + 9 }
    status { :pending }
    notes { nil }
  end
end
