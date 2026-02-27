class Review < ApplicationRecord
  belongs_to :user
  belongs_to :book
  has_many :review_replies, dependent: :destroy

  validates :rating, presence: true, inclusion: { in: 1..5 }
  validates :review, presence: true, length: { minimum: 5 }
  validate :author_cannot_review_own_book

  after_create_commit :broadcast_book_updates
  after_create_commit :enqueue_notifications

  private

  def broadcast_book_updates
    broadcast_append_to(
      book,
      target: "reviews",
      partial: "reviews/review",
      locals: { review: self }
    )

    broadcast_replace_to(
      book,
      target: "average_rating",
      partial: "books/average_rating",
      locals: { book: book }
    )
  end

  def enqueue_notifications
    ReviewNotificationJob.perform_later(id)
  end

  def author_cannot_review_own_book
    return unless user&.author?
    return unless book&.authors&.exists?(id: user.author.id)

    errors.add(:base, "Authors cannot review their own books.")
  end
end
