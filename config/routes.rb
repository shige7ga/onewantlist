Rails.application.routes.draw do
  devise_for :users, skip: :passwords, controllers: {
    registrations: "users/registrations",
    sessions: "users/sessions"
  }

  resources :wants, except: [ :index ] do
    patch :update_status, on: :member
    patch :update_due_date, on: :member
  end

  resource :random_want, only: %i[ show edit ] do
    post :draw
  end
  resource :memo, only: %i[ show update ]

  namespace :guest do
    resource :user, only: :show
  end

  namespace :admin do
    root "dashboards#show"

    resources :users, only: :index do
      patch :update_role, on: :member
    end
  end

  get "mypage", to: "users#show", as: :mypage
  resource :status, only: :show
  root "top#index"

  # 静的ページ
  get "/about", to: "static_pages#about", as: :about
  get "/guide", to: "static_pages#guide", as: :guide
  get "/terms", to: "static_pages#terms", as: :terms
  get "/privacy", to: "static_pages#privacy", as: :privacy
  get "/contact", to: "static_pages#contact", as: :contact

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
