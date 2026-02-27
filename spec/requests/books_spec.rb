require "rails_helper"

RSpec.describe "Books", type: :request do
  describe "GET /books" do
    it "renders paginated results with default page" do
      books = create_list(:book, 15)
      expected_titles = books.sort_by(&:created_at).reverse.first(12).map(&:title)
      hidden_titles = books.sort_by(&:created_at).reverse.drop(12).map(&:title)

      get books_path

      expect(response).to have_http_status(:ok)
      expected_titles.each do |title|
        expect(response.body).to include(title)
      end

      hidden_titles.each do |title|
        expect(response.body).not_to include(title)
      end
    end

    it "filters by category and tag" do
      category = create(:category, name: "Tech")
      other = create(:category, name: "Fiction")
      tag = create(:tag, name: "rails")
      other_tag = create(:tag, name: "novel")

      matching = create(:book, category: category)
      matching.tags << tag

      non_matching = create(:book, category: other)
      non_matching.tags << other_tag

      get books_path(category_id: category.id, tag: "rails")

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(matching.title)
      expect(response.body).not_to include(non_matching.title)
    end
  end
end
