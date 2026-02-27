class UserMailer < ApplicationMailer
  def signup_success(user, role)
    @user = user
    @role = role.to_s.downcase == "author" ? "author" : "user"

    mail(to: @user.email, subject: "Welcome to BOOK-STORE-APP")
  end

  def review_reply_notification(user, review_reply)
    @user = user
    @review_reply = review_reply
    @review = review_reply.review
    @book = @review.book
    @author = review_reply.user

    mail(to: @user.email, subject: "Author replied to your review on #{@book.title}")
  end
end
