Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: "users/registrations" }
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  post "webhooks/api_video", to: "webhooks/api_video#create"

  if Rails.env.test?
    # Stub local de l'endpoint d'upload api.video, ciblé par le navigateur
    # dans les system specs (cf. config.x.api_video.upload_url). Le token
    # "to-fail" simule un échec d'envoi.
    post "__test__/api_video_upload", to: ->(env) {
      params = Rack::Request.new(env).params

      if params["token"] == "to-fail"
        [ 500, { "Content-Type" => "application/json" }, [ "{}" ] ]
      else
        [ 201, { "Content-Type" => "application/json" }, [ { videoId: params["videoId"] }.to_json ] ]
      end
    }
  end

  get "concept", to: "pages#concept"
  get "evenements", to: "pages#evenements"
  get "mentions-legales", to: "pages#mentions_legales"
  get "confidentialite", to: "pages#confidentialite"
  get "recherche", to: "search#index", as: :recherche
  get "surprends-moi", to: "discovery#surprise", as: :surprise

  scope "espace-createur", as: :creator_space do
    resource :creation, only: [ :edit, :update ], controller: "creator_space/creations"

    resources :social_links, only: [ :create, :destroy ], controller: "creator_space/social_links" do
      member do
        patch :move_up
        patch :move_down
      end
    end

    resources :donation_widgets, only: [ :create, :update, :destroy ], controller: "creator_space/donation_widgets" do
      member do
        patch :move_up
        patch :move_down
      end
    end

    resources :contents, path: "contenus", controller: "creator_space/contents" do
      member do
        patch :publish
        patch :unpublish
        patch :uploaded
      end
    end

    resource :dashboard, only: [ :show ], controller: "creator_space/dashboard"
  end

  namespace :admin do
    root to: "dashboard#show"
    resource :dashboard, only: [ :show ], controller: "dashboard"

    resources :users, only: [ :index ] do
      member do
        patch :update_role
        post :impersonate, to: "impersonations#create"
      end
    end

    resources :contents, only: [ :index ] do
      member do
        patch :disable
        patch :enable
      end
    end

    resources :thematiques, except: [ :show ]

    resources :home_rails, except: [ :show ] do
      member do
        patch :move_up
        patch :move_down
        patch :toggle_published
      end

      resources :home_rail_items, only: [ :create, :destroy ] do
        member do
          patch :move_up
          patch :move_down
        end
      end
    end
  end

  # Hors du namespace admin : pendant l'usurpation, current_user n'est plus
  # admin, mais doit pouvoir revenir à son compte.
  delete "impersonation", to: "impersonations#destroy", as: :impersonation

  post "watch_progress", to: "watch_progresses#create", as: :watch_progress

  resources :playlists, path: "mes-playlists" do
    resources :playlist_items, only: [ :create, :destroy ], path: "contenus" do
      member do
        patch :move_up
        patch :move_down
      end
    end
  end

  # Defines the root path route ("/")
  root "pages#home"

  slug = /[a-z0-9-]+/

  get "c/:creation_slug/:content_slug", to: "contents#show", as: :content,
      constraints: { creation_slug: slug, content_slug: slug }
  get "c/:creation_slug", to: "creations#show", as: :creation, constraints: { creation_slug: slug }

  # Catch-all profile route — must stay last so it never shadows the routes above.
  get ":username", to: "profiles#show", as: :profile, constraints: { username: /[a-z0-9_-]+/ }
end
