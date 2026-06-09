Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "saml#index"

  get "login_get", to: "saml#login_get"
  get "login_post", to: "saml#login_post"
  post "logout", to: "saml#logout"
  post "slo_logout", to: "saml#slo_logout"
  post "consume", to: "saml#consume"
  get "failure_to_proof", to: "saml#failure_to_proof"
end
