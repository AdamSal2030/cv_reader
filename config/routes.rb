Rails.application.routes.draw do
  resource :session
  resource :registration, only: %i[ new create ]
  resources :passwords, param: :token

  # Recruiter-invited candidates set their password via this link
  resources :invitations, only: %i[ edit update ], param: :token

  # Onboarding step 1 — upload a CV
  resources :candidate_documents, only: %i[ new create show ]

  # Onboarding step 2 — review & complete the profile
  resource :candidate_profile, only: %i[ edit update ]

  # Recruiter/admin area (separate namespace, admin-only)
  namespace :admin do
    root "candidates#index"
    resources :candidates, only: %i[ index show new create update ]
    resource :candidate_import, only: %i[ new create ]
    resources :skills, only: :index
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "home#index"
end
