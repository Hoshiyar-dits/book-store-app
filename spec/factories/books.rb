FactoryBot.define do
  factory :book do
    association :category
    sequence(:title) { |n| "Book #{n}" }
    description { "A well-structured sample description for testing." }
    price { 9.99 }
  end
end
