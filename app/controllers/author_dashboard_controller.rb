class AuthorDashboardController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_author!

  def index
    begin
      @books = Book.with_associations
        .includes(reviews: [ :user, { review_replies: :user } ])
        .order(created_at: :desc)
    rescue StandardError => e
      handle_exception(e)
    end
  end

  def show
    begin
      @books = current_author.books
        .with_associations
        .includes(reviews: [ :user, { review_replies: :user } ])
        .order(created_at: :desc)
    rescue StandardError => e
      handle_exception(e)
    end
  end

  private

  def ensure_author!
    return if author_account?

    redirect_to become_author_path, alert: "Author access required. Please upgrade your account."
  end
end
