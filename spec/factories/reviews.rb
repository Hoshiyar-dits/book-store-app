FactoryBot.define do
  factory :review do
    association :user
    association :book
    rating { 5 }
    review { "Excellent depth and very readable." }
  end
end
