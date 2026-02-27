User.find_or_create_by!(email: "reader@example.com") do |user|
  user.name = "Reader User"
  user.password = "password123"
  user.password_confirmation = "password123"
end

books_dir = Rails.root.join("books")

imports = [
  {
    category: "Science Fiction",
    book: {
      title: "Orbital Shadows",
      description: "A deep-space mystery spanning abandoned colonies and hidden AI archives.",
      price: 19.99
    },
    authors: [ "Ada Mercer", "Jon Sloan" ],
    tags: [ "space", "mystery", "bestseller" ],
    cover_photo_path: books_dir.join("orbital_shadows.jpg").to_s
  },
  {
    category: "Technology",
    book: {
      title: "Rails in Production",
      description: "A practical guide for building and operating robust Rails systems.",
      price: 29.50
    },
    authors: [ "Iris Chen" ],
    tags: [ "rails", "engineering", "backend" ],
    cover_photo_path: books_dir.join("rails_in_production.jpg").to_s
  },
  {
    category: "Fantasy",
    book: {
      title: "The Ember Archive",
      description: "Ancient libraries, lost kingdoms, and a reluctant apprentice mage.",
      price: 15.25
    },
    authors: [ "Milo Hart" ],
    tags: [ "fantasy", "adventure" ],
    cover_photo_path: books_dir.join("the_ember_archive.jpg").to_s
  }
]

BookUpsertService.new(imports).call

reader = User.find_by!(email: "reader@example.com")
Book.limit(3).each_with_index do |book, index|
  Review.find_or_create_by!(user: reader, book: book, rating: (index % 5) + 1) do |review|
    review.review = "Seed review #{index + 1} for #{book.title}"
  end
end
