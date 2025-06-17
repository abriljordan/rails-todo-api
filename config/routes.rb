Rails.application.routes.draw do
  # User registration and authentication
  post '/register', to: 'users#create'
  post '/login', to: 'sessions#create'
  delete '/logout', to: 'sessions#destroy'

  # Todo routes
  resources :todos

  # Frontend routes (serve the HTML file)
  get '/login', to: 'pages#index'
  get '/register', to: 'pages#index'
  
  # Root route to serve the frontend
  root to: 'pages#index'

  # Health check route
  get "up" => "rails/health#show", as: :rails_health_check

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.

  # Defines the root path route ("/")
  # root "posts#index"
end
