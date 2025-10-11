Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  scope :api, defaults: { format: :json } do
    namespace :v1 do
      get "health", to: "health#ping"
    end
  end
end