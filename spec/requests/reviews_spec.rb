require "rails_helper"

RSpec.describe "Reviews", type: :request do
  let(:book) { create(:book) }

  describe "POST /books/:book_id/reviews" do
    let(:params) { { review: { rating: 5, review: "Solid and practical book." } } }

    it "returns 401 from middleware when unauthenticated" do
      post book_reviews_path(book), params: params

      expect(response).to have_http_status(:unauthorized)
    end

    it "creates review when authenticated" do
      user = create(:user)
      sign_in user

      expect do
        post book_reviews_path(book), params: params
      end.to change(Review, :count).by(1)

      expect(response).to redirect_to(book_path(book))
    end
  end
end
