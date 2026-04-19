FactoryBot.define do
  factory :user do
    first_name { Faker::Name.first_name }
    last_name { Faker::Name.last_name }
    sequence(:email) { |n| "user#{n}@example.com" }
    password { "password123" }
    password_confirmation { "password123" }
    role { :employee }
    vacation_days_per_year { 20 }

    trait :manager do
      role { :manager }
    end

    trait :admin do
      role { :admin }
    end

    trait :with_department do
      association :department
    end
  end
end
