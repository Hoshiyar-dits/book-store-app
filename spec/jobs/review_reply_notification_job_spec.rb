require "rails_helper"

RSpec.describe ReviewReplyNotificationJob, type: :job do
  include ActiveJob::TestHelper

  it "sends an email to the reviewer when an author replies" do
    book = create(:book)
    author = create(:author)
    reviewer = create(:user)
    book.authors << author
    review = create(:review, book: book, user: reviewer)
    review_reply = review.review_replies.create!(user: author.user, body: "Thanks for your review.")

    ActionMailer::Base.deliveries.clear
    clear_enqueued_jobs

    perform_enqueued_jobs do
      described_class.perform_later(review_reply.id)
    end

    expect(ActionMailer::Base.deliveries.size).to eq(1)
    mail = ActionMailer::Base.deliveries.last
    expect(mail.to).to include(reviewer.email)
    expect(mail.subject).to include(book.title)
  end
end
