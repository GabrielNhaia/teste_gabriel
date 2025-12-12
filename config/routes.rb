Rails.application.routes.draw do
  devise_for :users, controllers: {
    sessions: 'users/sessions',
    registrations: 'users/registrations',
    passwords: 'users/passwords'
  }

  root "home#index"
  
  resources :contacts, only: [:index, :new, :edit]

  namespace :api do
    namespace :v1 do
      devise_for :users, 
                 path: '',
                 path_names: {
                   sign_in: 'login',
                   sign_out: 'logout',
                   registration: 'signup'
                 },
                 controllers: {
                   sessions: 'api/v1/sessions',
                   registrations: 'api/v1/registrations',
                   passwords: 'api/v1/passwords'
                 },
                 skip: [:sessions, :registrations, :passwords]

      devise_scope :user do
        post 'signup', to: 'registrations#create'
        post 'login', to: 'sessions#create'
        delete 'logout', to: 'sessions#destroy'
        post 'password', to: 'passwords#create'
        put 'password', to: 'passwords#update'
        patch 'password', to: 'passwords#update'
        delete 'account', to: 'registrations#destroy'
      end

      resources :contacts
      
      get 'addresses/search_cep', to: 'addresses#search_by_cep'
      get 'addresses/search', to: 'addresses#search_by_address'
      post 'addresses/geocode', to: 'addresses#geocode'
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
