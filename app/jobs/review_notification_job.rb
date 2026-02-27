class ReviewNotificationJob < ApplicationJob
  queue_as :default

  def perform(review_id)
    review = Review.includes(:user, book: :authors).find(review_id)
    book = review.book

    book.authors.find_each do |author|
      AuthorMailer.review_notification(author, review).deliver_now
    end
  end
end
