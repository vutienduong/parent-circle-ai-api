Rails.application.routes.draw do
  devise_for :users
  
  namespace :api do
    namespace :v1 do
      resources :users, only: [:index, :show, :update]
      resources :communities, only: [:index, :show, :create] do
        member do
          post :join
        end
        resources :posts, only: [:index, :show, :create]
      end
      resources :family_events
      resources :tasks
      resources :marketplace_items
      
      post 'chat/query', to: 'chat#query'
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
