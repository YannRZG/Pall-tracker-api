Rails.application.routes.draw do
  # =====================
  # NOTIFICATIONS
  # =====================
  get "notifications/index"
  get "notifications/mark_as_read"
  resources :notifications, only: [ :index ] do
    member do
      post :mark_as_read
    end
  end

  # =====================
  # SESSIONS
  # =====================
  post "/login", to: "sessions#create"
  delete "/logout", to: "sessions#destroy"
  get "/current_user", to: "sessions#show"

  # =====================
  # PUBLIC SIGNUP REQUESTS
  # =====================
  post "/signup-requests", to: "signup_requests#create"

  # =====================
  # INVITATIONS / SIGNUP FROM INVITE
  # =====================
  get "/invitations/:token", to: "invitations#show", as: :invitation
  post "/signup_from_invite", to: "users#signup_from_invite"

  get "/invitations/accept/:token", to: "invitations#accept", as: :accept_invitation
  get "/invitations/reject/:token", to: "invitations#reject", as: :reject_invitation

  # =====================
  # USERS / CONNECTIONS
  # =====================
  resources :users, only: [ :index ]
  resources :users_connections, only: [ :index, :create, :update, :destroy ]
  resources :roles, only: [ :index ]

  # =====================
  # DIRECTORY / DIRECTORY INVITATIONS
  # =====================
  resource :company_directory, only: [ :show ]
  resources :directory_entries, only: [ :index, :create, :destroy ]

  resources :directory_invitations, only: [ :index, :create, :show ] do
    collection do
      post "accept/:token", to: "directory_invitations#accept"
      post "reject/:token", to: "directory_invitations#reject"
    end
  end

  # =====================
  # PALETTES / BUSINESS
  # =====================
  resources :palette_records, only: [ :index, :show, :create, :update ] do
    post :validate, on: :member
    collection do
      get :debt
    end
  end

  resources :debts, only: [ :index ]

  # =====================
  # COMPANIES
  # =====================
  resources :companies, only: [] do
    collection do
      get :debts
    end
    member do
      get :dashboard
    end
  end

  # =====================
  # PROFILE
  # =====================
  get  "/profile",          to: "profiles#show"
  put  "/profile",          to: "profiles#update"
  put  "/profile/password", to: "profiles#update_password"

  # =====================
  # COMPANY ADMIN
  # =====================
  resources :company_users, only: [ :index, :update, :destroy ] do
    post :invite, on: :collection
  end

  # =====================
  # SAAS SUPER ADMIN
  # =====================
  namespace :admin do
    get "dashboard", to: "dashboard#index"
    resources :companies, only: [ :index, :create, :destroy ]
    resources :users, only: [ :index, :update, :create ]

    resources :signup_requests, only: [] do
      member do
        post :approve
        post :reject
      end
    end
  end
end
