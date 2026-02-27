class Author < ApplicationRecord
  belongs_to :user
  has_many :book_authors, dependent: :destroy
  has_many :books, through: :book_authors

  validates :user_id, uniqueness: true

  def display_name
    user.name
  end

  def notification_email
    user.email
  end
end
