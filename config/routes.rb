Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :request_records, only: [:create, :show] do
        member do
          post :cancel
        end
      end
    end
  end
end