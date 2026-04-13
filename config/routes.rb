Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "short_links#index"

  resources :short_links, only: %i[index create show destroy]
  get "/:slug", to: "redirects#show", as: :short
end
