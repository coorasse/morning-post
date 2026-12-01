Rails.application.routes.draw do
  root "subscriptions#new"

  resources :subscriptions, only: %i[new create]
  resource :confirmation, only: %i[show create]
  resource :unsubscription, only: %i[show create]

  mount LetterThief::Engine => "/letter_thief" if Rails.env.development?

  get "up" => "rails/health#show", as: :rails_health_check
end
