require "rails_helper"

RSpec.describe "N+1 protection", type: :request do
  it "keeps books#index query count bounded" do
    category = create(:category)
    authors = create_list(:author, 3)
    tags = create_list(:tag, 3)

    create_list(:book, 8, category: category).each do |book|
      book.authors << authors
      book.tags << tags
    end

    baseline = count_queries { get books_path }

    create_list(:book, 8, category: category).each do |book|
      book.authors << authors
      book.tags << tags
    end

    expanded = count_queries { get books_path }

    expect(expanded).to be <= baseline + 3
  end

  it "keeps books#show query count bounded for many reviews" do
    book = create(:book)
    create(:author).tap { |a| book.authors << a }
    create(:tag, name: "tag-a").tap { |t| book.tags << t }
    create_list(:review, 10, book: book)

    baseline = count_queries { get book_path(book) }

    create_list(:review, 20, book: book)
    expanded = count_queries { get book_path(book) }

    expect(expanded).to be <= baseline + 3
  end
end
