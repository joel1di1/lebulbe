Rails.application.routes.draw do
  devise_for :users
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  post "webhooks/api_video", to: "webhooks/api_video#create"

  get "concept", to: "pages#concept"
  get "evenements", to: "pages#evenements"
  get "mentions-legales", to: "pages#mentions_legales"
  get "confidentialite", to: "pages#confidentialite"
  get "recherche", to: "pages#recherche"

  # Defines the root path route ("/")
  root "pages#home"

  slug = /[a-z0-9-]+/

  get "c/:creation_slug/:content_slug", to: "contents#show", as: :content,
      constraints: { creation_slug: slug, content_slug: slug }
  get "c/:creation_slug", to: "creations#show", as: :creation, constraints: { creation_slug: slug }

  # Catch-all profile route — must stay last so it never shadows the routes above.
  get ":username", to: "profiles#show", as: :profile, constraints: { username: /[a-z0-9_-]+/ }
end
