class ApplicationMailer < ActionMailer::Base
  default from: -> { formatted_from_address }
  layout "mailer"

  private

  def formatted_from_address
    name = ENV.fetch("MAIL_FROM_NAME", "BOOK-STORE-APP")
    address = ENV["MAIL_FROM_ADDRESS"] || ENV["mail_from_address"] || "no-reply@example.com"
    "#{name} <#{address}>"
  end
end
