class AuthorMailer < ApplicationMailer
  def review_notification(author, review)
    @author = author
    @review = review
    @book = review.book
    @reviewer = review.user

    mail(to: author.notification_email, subject: "New review for #{@book.title}")
  end
end
