class ReviewReply < ApplicationRecord
  belongs_to :review
  belongs_to :user

  validates :body, presence: true, length: { minimum: 2 }

  after_create_commit :enqueue_notification

  private

  def enqueue_notification
    ReviewReplyNotificationJob.perform_later(id)
  end
end
