FactoryBot.define do
  factory :department do
    name { Faker::Commerce.department(max: 1, fixed_amount: true) + " #{SecureRandom.hex(4)}" }
  end
end
