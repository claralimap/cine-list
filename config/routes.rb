Rails.application.routes.draw do
  root to: "lists#index"

  resources :lists, only: [:index, :show, :new, :create, :destroy] do
    resources :bookmarks, only: [:new, :create]
    resources :reviews, only: [:create, :destroy]
  end

  resources :bookmarks, only: [:destroy] do
    resources :bookmark_reviews, only: [:new, :create, :destroy]
  end

  get  "/reviews",              to: "reviews#index",          as: "reviews"
  get  "/recommendations",      to: "recommendations#index",  as: "recommendations"
  get  "/search_movies",         to: "search_movies#index"
  get  "/search_poster",        to: "search_poster#index"
  post "/generate_poster",      to: "generate_poster#create"
  post "/generate_description", to: "generate_description#create"
  post "/summarize_reviews",    to: "summarize_reviews#create"
end
