class ReviewAuthMiddleware
  def initialize(app)
    @app = app
  end

  def call(env)
    request = ActionDispatch::Request.new(env)
    return @app.call(env) unless review_create_request?(request)

    warden = env["warden"]
    return @app.call(env) if warden&.authenticated?

    unauthorized_response
  end

  private

  def review_create_request?(request)
    request.post? && request.path.match?(%r{\A/books/\d+/reviews\z})
  end

  def unauthorized_response
    [
      401,
      { "Content-Type" => "application/json" },
      [ { error: "Unauthorized" }.to_json ]
    ]
  end
end
