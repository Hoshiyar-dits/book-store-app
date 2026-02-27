class BooksController < ApplicationController
  PER_PAGE_DEFAULT = 12
  PER_PAGE_MAX = 50
  before_action :authenticate_user!, only: %i[new create edit update destroy]
  before_action :ensure_author!, only: %i[new create edit update destroy]
  before_action :set_book_for_owner_actions, only: %i[edit update destroy]

  def index
    begin
      @categories = Category.order(:name)
      @selected_category_id = params[:category_id].presence
      @selected_tag = params[:tag].to_s.strip.downcase.presence

      @page = [ params.fetch(:page, 1).to_i, 1 ].max
      @per_page = [ [ params.fetch(:per_page, PER_PAGE_DEFAULT).to_i, 1 ].max, PER_PAGE_MAX ].min

      scope = Book.with_associations.order(created_at: :desc)
      scope = scope.where(category_id: @selected_category_id) if @selected_category_id.present?
      scope = scope.joins(:tags).where(tags: { name: @selected_tag }).distinct if @selected_tag.present?

      @total_count = scope.count
      @total_pages = [ (@total_count.to_f / @per_page).ceil, 1 ].max
      @page = @total_pages if @page > @total_pages
      @offset = (@page - 1) * @per_page

      @books = scope.limit(@per_page).offset(@offset)
    rescue StandardError => e
      handle_exception(e)
    end
  end

  def show
    begin
      @book = Book.with_associations
        .includes(reviews: [ :user, { review_replies: :user } ])
        .find(params[:id])

      @reviews = @book.reviews.includes(:user, review_replies: :user).order(created_at: :desc)
      @review = Review.new
      @can_reply_to_reviews = current_author.present? && @book.authors.exists?(id: current_author.id)
    rescue StandardError => e
      handle_exception(e)
    end
  end

  def new
    begin
      @book = Book.new
      set_form_collections
    rescue StandardError => e
      handle_exception(e)
    end
  end

  def create
    begin
      @book = Book.new(book_params)
      set_form_collections

      if @book.save
        @book.authors << current_author unless @book.authors.exists?(id: current_author.id)
        assign_tags(@book)
        redirect_to @book, notice: "Book created successfully."
      else
        render :new, status: :unprocessable_entity
      end
    rescue StandardError => e
      handle_exception(e)
    end
  end

  def edit
    begin
      set_form_collections
      @book_tag_names = @book.tags.pluck(:name).join(", ")
    rescue StandardError => e
      handle_exception(e)
    end
  end

  def update
    begin
      set_form_collections
      if @book.update(book_params)
        assign_tags(@book)
        redirect_to @book, notice: "Book updated successfully."
      else
        @book_tag_names = params.dig(:book, :tag_names).to_s
        render :edit, status: :unprocessable_entity
      end
    rescue StandardError => e
      handle_exception(e)
    end
  end

  def destroy
    begin
      @book.destroy!
      redirect_to my_books_path, notice: "Book deleted successfully."
    rescue StandardError => e
      handle_exception(e)
    end
  end

  private

  def ensure_author!
    return if author_account?

    redirect_to become_author_path, alert: "Only author accounts can manage books. Please upgrade your account."
  end

  def book_params
    params.require(:book).permit(:title, :description, :price, :category_id, :cover_photo)
  end

  def assign_tags(book)
    selected_ids = params.dig(:book, :tag_ids).to_a.reject(&:blank?).map(&:to_i)
    selected_tags = Tag.where(id: selected_ids).to_a
    custom_names = params.dig(:book, :tag_names).to_s.split(",").map { |name| name.strip.downcase }.reject(&:blank?).uniq
    custom_tags = custom_names.map { |name| Tag.find_or_create_by!(name: name) }
    tags = (selected_tags + custom_tags).uniq
    book.tags = tags
  end

  def set_form_collections
    @categories = Category.order(:name)
    @all_tags = Tag.order(:name)
  end

  def set_book_for_owner_actions
    @book = Book.with_associations.find(params[:id])
    return if current_author && @book.authors.exists?(id: current_author.id)

    redirect_to my_books_path, alert: "You can edit or delete only your own books."
  end
end
