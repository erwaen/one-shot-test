FactoryBot.define do
  factory :time_off_type do
    sequence(:name) { |n| [ "Vacation", "Sick Leave", "Personal" ][n % 3] + " #{n}" }
  end

  factory :vacation_type, class: "TimeOffType" do
    name { "Vacation" }
  end
end
