Rails.application.routes.draw do
  devise_for :users
  
  namespace :api do
    namespace :v1 do
      # Authentication routes
      post 'login', to: 'authentication#login'
      post 'logout', to: 'authentication#logout'
      post 'register', to: 'registrations#create'
      post 'signup', to: 'registrations#create'
      
      # Password routes
      post 'forgot-password', to: 'passwords#forgot'
      post 'reset-password', to: 'passwords#reset'
      put 'change-password', to: 'passwords#change'
      
      # Profile routes
      get 'profile', to: 'profile#show'
      put 'profile', to: 'profile#update'
      delete 'profile', to: 'profile#delete_account'
      
      # Notification routes
      resources :notifications, only: [:index, :show, :update, :destroy] do
        collection do
          patch :mark_all_as_read
          get :unread_count
        end
      end
      
      # Main resource routes
      resources :users, only: [:show, :update]
      resources :communities do
        member do
          post :join
          delete :leave
          get :members
        end
      end
      resources :posts do
        collection do
          get :my_posts
        end
        member do
          get :by_community
        end
      end
      
      resources :family_events
      
      resources :tasks do
        member do
          patch :toggle_completed
        end
        collection do
          patch :bulk_update
        end
      end
      resources :chat, only: [:create] do
        collection do
          post :query
        end
      end
      resources :marketplace_items
      
      get 'dashboard', to: 'dashboard#index'
      get 'dashboard/engagement', to: 'dashboard#engagement'
      get 'dashboard/stats', to: 'dashboard#stats'
    end
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by uptime monitors and load balancers.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
