require "digest"
require "pathname"
require "securerandom"
require "stringio"

class BookUpsertService
  def initialize(payloads)
    @payloads = Array(payloads)
  end

  def call
    ActiveRecord::Base.transaction do
      @payloads.each { |payload| upsert_one(payload.deep_symbolize_keys) }
    end
  end

  private

  def upsert_one(payload)
    category = Category.find_or_create_by!(name: payload.fetch(:category).to_s.strip)

    book_attributes = payload.fetch(:book)
    book = Book.find_or_initialize_by(title: book_attributes.fetch(:title).to_s.strip, category: category)
    book.assign_attributes(
      description: book_attributes[:description],
      price: book_attributes.fetch(:price)
    )
    book.save!

    sync_authors(book, payload[:authors] || [])
    sync_tags(book, payload[:tags] || [])
    attach_cover(book, payload[:cover_photo_path])

    book
  end

  def sync_authors(book, author_names)
    authors = author_names.map do |name|
      author_name = name.to_s.strip
      base_slug = author_name.downcase.gsub(/[^a-z0-9]+/, ".").gsub(/\A\.|\.\z/, "")
      base_slug = "author" if base_slug.blank?

      user = find_or_create_author_user(base_slug, author_name)
      Author.find_or_create_by!(user: user)
    end
    book.authors = authors
  end

  def sync_tags(book, tag_names)
    tags = tag_names.map do |name|
      normalized = name.to_s.strip.downcase
      Tag.find_or_create_by!(name: normalized)
    end
    book.tags = tags
  end

  def attach_cover(book, cover_photo_path)
    return if cover_photo_path.blank?
    return unless File.exist?(cover_photo_path)

    checksum = Digest::SHA256.file(cover_photo_path).hexdigest
    return if book.cover_photo.attached? && book.cover_photo.blob.metadata["seed_checksum"] == checksum

    file_data = File.binread(cover_photo_path)
    book.cover_photo.attach(
      io: StringIO.new(file_data),
      filename: File.basename(cover_photo_path),
      content_type: Marcel::MimeType.for(Pathname.new(cover_photo_path), name: File.basename(cover_photo_path)),
      metadata: { seed_checksum: checksum }
    )
  end

  def find_or_create_author_user(base_slug, author_name)
    email = "#{base_slug}@example.test"
    existing = User.find_by(email: email)
    return existing if existing

    suffix = 1
    while User.exists?(email: email)
      email = "#{base_slug}.#{suffix}@example.test"
      suffix += 1
    end

    password = SecureRandom.hex(16)
    User.create!(
      name: author_name,
      email: email,
      password: password,
      password_confirmation: password
    )
  end
end
