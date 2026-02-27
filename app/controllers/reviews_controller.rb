class ReviewsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_book

  def create
    begin
      @review = @book.reviews.build(review_params.merge(user: current_user))

      if @review.save
        respond_to do |format|
          format.html { redirect_to @book, notice: "Review created." }
          format.turbo_stream
        end
      else
        @reviews = @book.reviews.includes(:user).order(created_at: :desc)
        respond_to do |format|
          format.html { render "books/show", status: :unprocessable_entity }
          format.turbo_stream { render :create, status: :unprocessable_entity }
        end
      end
    rescue StandardError => e
      handle_exception(e)
    end
  end

  private

  def set_book
    @book = Book.with_associations.find(params[:book_id])
  end

  def review_params
    params.require(:review).permit(:rating, :review)
  end
end
