require "rails_helper"

RSpec.describe Review, type: :model do
  it { is_expected.to belong_to(:user) }
  it { is_expected.to belong_to(:book) }
  it { is_expected.to validate_inclusion_of(:rating).in_range(1..5) }
  it { is_expected.to validate_length_of(:review).is_at_least(5) }
end
