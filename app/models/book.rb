class Book < ApplicationRecord
  belongs_to :category

  has_many :book_authors, dependent: :destroy
  has_many :authors, through: :book_authors
  has_many :reviews, dependent: :destroy
  has_many :book_tags, dependent: :destroy
  has_many :tags, through: :book_tags

  has_one_attached :cover_photo

  validates :title, presence: true
  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0 }

  scope :with_associations, lambda {
    includes(
      :category,
      :authors,
      :tags,
      { cover_photo_attachment: :blob }
    )
  }

  def average_rating
    reviews.average(:rating).to_f.round(2)
  end
end
