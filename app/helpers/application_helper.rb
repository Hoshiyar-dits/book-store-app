module ApplicationHelper
  def pagination_window(current_page, total_pages, radius: 2)
    start_page = [ current_page - radius, 1 ].max
    end_page = [ current_page + radius, total_pages ].min
    (start_page..end_page).to_a
  end

  def cover_photo_for(book, resize_to: [200, 300])
    return content_tag(:div, "No cover", class: "cover-placeholder") unless book.cover_photo.attached?

    if book.cover_photo.variable?
      image_tag(book.cover_photo.variant(resize_to_limit: resize_to), alt: book.title)
    else
      image_tag(book.cover_photo, alt: book.title)
    end
  end

  def star_icons(rating, out_of: 5)
    filled = rating.to_i.clamp(0, out_of)
    empty = out_of - filled
    "#{"★" * filled}#{"☆" * empty}"
  end

  def rating_breakdown_from_reviews(reviews)
    counts = reviews.each_with_object(Hash.new(0)) { |review, acc| acc[review.rating.to_i] += 1 }
    (1..5).each_with_object({}) { |star, hash| hash[star] = counts[star] || 0 }
  end
end
