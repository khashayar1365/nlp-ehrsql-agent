Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  scope :api, defaults: { format: :json } do
    namespace :v1 do
      get  "health", to: "health#ping"
      resources :patients, only: [:index, :show]
      get  "patients/by_mrn/:mrn", to: "patients#by_mrn"
      post "sql", to: "sql#create"
    end
  end
end