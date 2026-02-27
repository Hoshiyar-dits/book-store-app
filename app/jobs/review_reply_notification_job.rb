class ReviewReplyNotificationJob < ApplicationJob
  queue_as :default

  def perform(review_reply_id)
    review_reply = ReviewReply.includes(:user, review: [ :user, :book ]).find_by(id: review_reply_id)
    return unless review_reply

    review = review_reply.review
    reviewer = review.user
    return unless reviewer
    return if reviewer.id == review_reply.user_id

    UserMailer.review_reply_notification(reviewer, review_reply).deliver_now
  end
end
