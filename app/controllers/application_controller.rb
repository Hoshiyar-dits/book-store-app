class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  helper_method :current_author, :author_account?, :book_owned_by_current_author?

  private

  def handle_exception(exception)
    Rails.logger.error("[#{self.class.name}] #{exception.class}: #{exception.message}")
    Rails.logger.error(exception.backtrace&.first(15)&.join("\n"))
    render_internal_server_error
  end

  def render_internal_server_error
    return if performed?

    respond_to do |format|
      format.html { render "errors/internal_server_error", status: :internal_server_error }
      format.any { head :internal_server_error }
    end
  end

  def current_author
    return nil unless current_user

    Author.find_by(user_id: current_user.id)
  end

  def author_account?
    current_author.present?
  end

  def book_owned_by_current_author?(book)
    return false unless current_author

    book.authors.any? { |author| author.id == current_author.id }
  end
end
