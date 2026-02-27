require "rails_helper"
require "base64"
require "tempfile"

RSpec.describe BookUpsertService, type: :service do
  it "upserts books, categories, authors and tags idempotently" do
    pixel_png = Base64.decode64("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO7ZCbEAAAAASUVORK5CYII=")
    file = Tempfile.new([ "cover", ".png" ])
    file.binmode
    file.write(pixel_png)
    file.rewind

    payload = {
      category: "Technology",
      book: { title: "Practical Rails", description: "Guide", price: 20.0 },
      authors: [ "Alex Doe" ],
      tags: [ "Rails", "Backend" ],
      cover_photo_path: file.path
    }

    2.times { described_class.new([ payload ]).call }

    expect(Category.count).to eq(1)
    expect(Book.count).to eq(1)
    expect(Author.count).to eq(1)
    expect(Tag.count).to eq(2)
    expect(Book.first.cover_photo).to be_attached
  ensure
    file.close! if file
  end
end
