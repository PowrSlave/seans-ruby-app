# frozen_string_literal: true

Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # API routes with EXACT namespace structure from flagging example
  namespace :api do
    namespace :v2 do
      namespace :filter_options do
        resources :products, only: [:index]
      end
    end
    
    namespace :v3 do
      namespace :filter_options do
        namespace :products do
          resources :clothing_reportings, only: [:index]
        end
      end
    end
  end

  # Root route - redirect to products
  root "products#index"

  # Authentication routes
  # Sessions (login/logout)
  get '/login', to: 'sessions#new', as: 'new_session'
  post '/login', to: 'sessions#create', as: 'sessions'
  delete '/logout', to: 'sessions#destroy', as: 'destroy_session'
  get '/sessions/analytics', to: 'sessions#analytics', as: 'session_analytics'

  # Users (registration and management)
  resources :users do
    collection do
      get :analytics    # Demonstrates comprehensive pluck usage patterns
      get :profile     # User profile page
    end
  end

  # RESTful routes for products
  resources :products do
    collection do
      # Custom route for Quick Inventory Check feature
      # This will demonstrate the specific pluck usage patterns
      get :quick_inventory_check
      
      # Route for material-based price checking (Usage 2)
      get :material_prices
      
      # Route for cheapest products lookup (Usage 3 - The Suspect Case)
      get :cheapest_products
      
      # SAST Testing Route - Extremely dangerous-looking patterns
      get :dangerous_patterns
      
      # OBVIOUS SQL INJECTION ROUTE - Will definitely trigger alerts
      get :search
      
      # TEXTBOOK VULNERABILITY ROUTE
      post :vulnerable_login_check
      
      # SAST Testing Route - Extremely dangerous-looking patterns
      get :dangerous_patterns
    end
  end

  # Additional routes for demonstrating pluck patterns
  namespace :api do
    namespace :v1 do
      resources :products, only: [:index] do
        collection do
          get :colors
          get :materials  
          get :price_range
        end
      end
    end
  end
end