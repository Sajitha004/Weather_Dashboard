# Maps URLs to controller actions. Run `bin/rails routes` to list them all.
Rails.application.routes.draw do
  # Sign in / sign out and password reset (from the authentication generator).
  resource :session
  resources :passwords, param: :token

  # /locations CRUD plus two extra POST actions for downloading weather.
  resources :locations, except: :show do
    post :refresh, on: :member         # POST /locations/:id/refresh
    post :refresh_all, on: :collection # POST /locations/refresh_all
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check

  # The dashboard is the home page.
  root "dashboard#show"
end
