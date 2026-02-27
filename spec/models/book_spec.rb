require "rails_helper"

RSpec.describe Book, type: :model do
  it { is_expected.to belong_to(:category) }
  it { is_expected.to have_many(:authors).through(:book_authors) }
  it { is_expected.to have_many(:reviews).dependent(:destroy) }
  it { is_expected.to have_many(:tags).through(:book_tags) }
  it { is_expected.to validate_presence_of(:title) }
  it { is_expected.to validate_presence_of(:price) }
  it { is_expected.to validate_numericality_of(:price).is_greater_than_or_equal_to(0) }

  describe "#average_rating" do
    it "returns rounded average to 2 decimals" do
      book = create(:book)
      create(:review, book: book, rating: 5)
      create(:review, book: book, rating: 4)
      create(:review, book: book, rating: 4)

      expect(book.average_rating).to eq(4.33)
    end
  end
end
