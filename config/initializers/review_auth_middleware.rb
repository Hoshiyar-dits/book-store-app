require Rails.root.join("lib/review_auth_middleware")

Rails.application.config.middleware.insert_after Warden::Manager, ReviewAuthMiddleware
