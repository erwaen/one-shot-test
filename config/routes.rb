Rails.application.routes.draw do
  devise_for :users

  root to: "time_off_requests#index"

  resources :time_off_requests do
    member do
      post :cancel
      post :approve
      post :deny
    end
  end

  resources :approvals, only: [ :create ]
  resources :users, only: [ :index, :show, :edit, :update ]

  namespace :api do
    namespace :v1 do
      resources :time_off_requests, only: [ :index, :show, :create, :update ]
      resources :approvals, only: [ :create ]
      resources :users, only: [ :index, :show ]
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
