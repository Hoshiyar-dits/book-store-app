require "rails_helper"

RSpec.describe ReviewNotificationJob, type: :job do
  include ActiveJob::TestHelper

  it "sends one email per author" do
    book = create(:book)
    author1 = create(:author)
    author2 = create(:author)
    book.authors << [ author1, author2 ]
    review = create(:review, book: book)

    ActionMailer::Base.deliveries.clear

    perform_enqueued_jobs do
      described_class.perform_later(review.id)
    end

    expect(ActionMailer::Base.deliveries.size).to eq(2)
    expect(ActionMailer::Base.deliveries.map(&:to).flatten).to include(
      author1.notification_email,
      author2.notification_email
    )
  end
end
