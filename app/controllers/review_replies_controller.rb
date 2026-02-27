class ReviewRepliesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_book
  before_action :set_review
  before_action :ensure_can_reply!

  def create
    begin
      @review_reply = @review.review_replies.build(review_reply_params.merge(user: current_user))

      if @review_reply.save
        redirect_to book_path(@book, anchor: "review_#{@review.id}"), notice: "Reply added."
      else
        redirect_to book_path(@book, anchor: "review_#{@review.id}"), alert: @review_reply.errors.full_messages.to_sentence
      end
    rescue StandardError => e
      handle_exception(e)
    end
  end

  private

  def set_book
    @book = Book.with_associations.find(params[:book_id])
  end

  def set_review
    @review = @book.reviews.find(params[:review_id])
  end

  def ensure_can_reply!
    authored_book = current_author.present? && @book.authors.exists?(id: current_author.id)
    return if authored_book && @review.user_id != current_user.id

    redirect_to @book, alert: "You are not allowed to reply to this review."
  end

  def review_reply_params
    params.require(:review_reply).permit(:body)
  end
end
