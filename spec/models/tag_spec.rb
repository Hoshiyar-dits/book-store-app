require "rails_helper"

RSpec.describe Tag, type: :model do
  subject(:tag) { build(:tag) }

  it { is_expected.to validate_presence_of(:name) }
  it { is_expected.to validate_uniqueness_of(:name).case_insensitive }

  it "normalizes names to lowercase" do
    tag = create(:tag, name: "  Ruby  ")
    expect(tag.name).to eq("ruby")
  end
end
