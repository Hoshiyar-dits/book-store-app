require "rails_helper"

RSpec.describe "Live review updates", type: :system, js: true do
  it "shows a new review on another session without reload" do
    user = create(:user, email: "live@example.com")
    book = create(:book, title: "Realtime Book")

    using_session(:viewer) do
      visit book_path(book)
      expect(page).to have_content("Average rating:")
      expect(page).to have_content("0.00")
    end

    using_session(:reviewer) do
      create(:review, book: book, user: user, rating: 5, review: "Fantastic live updates.")
    end

    using_session(:viewer) do
      expect(page).to have_content("Fantastic live updates.")
      expect(page).to have_content("5.00")
    end
  end
end
