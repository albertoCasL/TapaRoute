Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :bars, only: [:index, :create, :update, :destroy]
      resources :routes, only: [:create]
      resources :resenas, only: [:create]
    end
  end
end