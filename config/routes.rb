Rails.application.routes.draw do
  devise_for :users
  
  namespace :api do
    namespace :v1 do
      resources :users, only: [:show, :update]
      resources :communities do
        member do
          post :join
          delete :leave
        end
      end
      resources :posts
      resources :family_events
      resources :tasks
      resources :chat, only: [:create] do
        collection do
          post :query
        end
      end
      resources :marketplace_items
      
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
