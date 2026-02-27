class AuthorRolesController < ApplicationController
  before_action :authenticate_user!

  def new
    begin
      if author_account?
        redirect_to my_books_path, notice: "You already have author access."
      end
    rescue StandardError => e
      handle_exception(e)
    end
  end

  def create
    begin
      if author_account?
        redirect_to my_books_path, notice: "You already have author access."
        return
      end

      if params[:confirm] == "yes"
        ensure_current_user_name!
        current_user.create_author!
        redirect_to my_books_path, notice: "You are now an author and have author access."
      else
        redirect_to root_path, notice: "Author upgrade cancelled."
      end
    rescue StandardError => e
      handle_exception(e)
    end
  end

  private

  def ensure_current_user_name!
    return if current_user.name.present?

    fallback_name = current_user.email.to_s.split("@").first.to_s.tr("._-", " ").split.map(&:capitalize).join(" ")
    current_user.update!(name: fallback_name.presence || "User")
  end
end
