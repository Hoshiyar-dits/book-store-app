# Online Bookstore (Rails 7)

Production-style online bookstore with books, categories, authors, tags, cover photos, Devise authentication, middleware-protected review creation, background email jobs, Turbo Stream live updates, and no-gem pagination.

## Stack

- Ruby 3.2+
- Rails 7.2
- PostgreSQL
- Devise
- Active Storage (local in development)
- Active Job
- Turbo Streams / Action Cable
- RSpec + FactoryBot + Shoulda Matchers

## Setup

1. Install dependencies:
```bash
bundle install
```

2. Configure environment variables (PowerShell example):
```powershell
$env:DB_HOST="127.0.0.1"
$env:DB_PORT="5432"
$env:DB_USER="postgres"
$env:DB_PASSWORD="postgres"
$env:DB_NAME_DEVELOPMENT="book_store_app_development"
$env:DB_NAME_TEST="book_store_app_test"
$env:MAIL_HOST="smtp.gmail.com"
$env:MAIL_PORT="587"
$env:MAIL_USERNAME="your-email@gmail.com"
$env:MAIL_PASSWORD="your-app-password"
$env:MAIL_ENCRYPTION="tls"
$env:MAIL_FROM_ADDRESS="your-email@gmail.com"
$env:MAIL_FROM_NAME="BOOK-STORE-APP"
```

3. Create and migrate database:
```bash
bin/rails db:create db:migrate
```

4. Seed demo data:
```bash
bin/rails db:seed
```

5. Run server:
```bash
bin/rails server
```

Open: `http://localhost:3000`

## Test

```bash
bundle exec rspec
```

## Features Implemented

- `BooksController#index` with:
  - cover photo (or placeholder)
  - title/description/price/category/authors/tags
  - no-gem server-side pagination via `LIMIT/OFFSET`
  - filters: `category_id`, `tag`
  - eager loading for N+1 safety
- `BooksController#show` with:
  - book details
  - average rating (2 decimals)
  - review list
  - authenticated review form
  - Turbo subscription for live updates
- Role-based sign up:
  - choose `User` or `Author` at registration
  - author role creates linked `Author` profile (`authors.user_id`)
- Author dashboard:
  - `GET /my-books` shows author-owned books and reviews on those books
  - authors can add books from `GET /books/new`
- Review permissions:
  - authors cannot review their own books
  - authors can reply to reviews left by other users
- `ReviewsController#create`:
  - `before_action :authenticate_user!`
  - validation handling for HTML + Turbo
- Custom middleware:
  - rejects unauthenticated `POST /books/:book_id/reviews` with `401`
- Background jobs + email:
  - `ReviewNotificationJob` notifies all authors on new review
  - `AuthorMailer` HTML template
- Tags without gem:
  - `Tag` + `BookTag` join model with normalization/uniqueness
- Active Storage:
  - `Book` has one attached cover photo
  - variant rendering for variable images
- Upsert import service:
  - `BookUpsertService` supports transactional idempotent array import for category/authors/tags/book/cover
- RSpec:
  - model specs
  - request specs
  - job spec
  - service spec
  - system spec for live updates
  - bounded query (N+1) specs

## Routes

- `root` => `books#index`
- `devise_for :users`
- `resources :books, only: [:index, :show]` with nested `reviews#create`
- Action Cable mounted at `/cable`

## Notes

- Authors do not include an email column in the assignment schema. Notification emails are derived from author names via `Author#notification_email`.
- Development and production use SMTP for delivery (`MAIL_*` env variables).
- If you update `.env`, restart the Rails server so new SMTP values are loaded.

## Demo Capture Checklist

Capture and include:

1. Books index pagination controls working (`page`/`per_page`)
2. Live review update on book show in a second browser session
3. Email notification evidence in logs or mail delivery preview
