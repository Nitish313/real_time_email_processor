Rails.application.routes.draw do
  resources :emails, only: [:new, :create]
  root "emails#new"
end
