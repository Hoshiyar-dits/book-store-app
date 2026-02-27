Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check
  devise_for :users, controllers: { registrations: "users/registrations" }
  root "books#index"

  resources :books, only: %i[index show new create edit update destroy] do
    resources :reviews, only: :create do
      resources :review_replies, only: :create
    end
  end

  get "dashboard", to: "author_dashboard#index", as: :dashboard
  get "my-books", to: "author_dashboard#show", as: :my_books
  get "become-author", to: "author_roles#new", as: :become_author
  post "become-author", to: "author_roles#create"

  mount ActionCable.server => "/cable"
end
