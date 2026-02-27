require "securerandom"

class RemoveNameFromAuthorsAndRequireUser < ActiveRecord::Migration[7.2]
  class MigrationAuthor < ApplicationRecord
    self.table_name = "authors"
  end

  class MigrationUser < ApplicationRecord
    self.table_name = "users"
  end

  def up
    MigrationAuthor.reset_column_information
    MigrationUser.reset_column_information

    MigrationAuthor.find_each do |author|
      next if author.user_id.present?

      derived_name = if author.respond_to?(:name) && author[:name].present?
        author[:name]
      else
        "Author #{author.id}"
      end
      base_slug = derived_name.to_s.downcase.gsub(/[^a-z0-9]+/, ".").gsub(/\A\.|\.\z/, "")
      email = unique_email_for(base_slug.presence || "author")
      user = MigrationUser.create!(
        name: derived_name,
        email: email,
        encrypted_password: SecureRandom.hex(32),
        created_at: Time.current,
        updated_at: Time.current
      )

      author.update_columns(user_id: user.id)
    end

    remove_column :authors, :name, :string
    change_column_null :authors, :user_id, false
  end

  def down
    add_column :authors, :name, :string
    MigrationAuthor.reset_column_information
    MigrationAuthor.find_each do |author|
      user = MigrationUser.find_by(id: author.user_id)
      author.update_columns(name: user&.name || "Author #{author.id}")
    end
    change_column_null :authors, :user_id, true
  end

  private

  def unique_email_for(slug)
    candidate = "#{slug}@example.test"
    return candidate unless MigrationUser.exists?(email: candidate)

    suffix = 1
    loop do
      candidate = "#{slug}.#{suffix}@example.test"
      return candidate unless MigrationUser.exists?(email: candidate)

      suffix += 1
    end
  end
end
