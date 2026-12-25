Rails.application.routes.draw do
  root "lobbies#new"
  get "join" => "lobbies#join", :as => :join_by_code
  get "how-to-play" => "lobbies#how_to_play", :as => :how_to_play

  resources :games, only: [:create, :show], param: :code do
    member do
      post :start
      post :restart
      post :ready
      post :forfeit
    end
    resources :players, only: [:new, :create] do
      collection do
        get :join
        post :continue
      end
    end
    resources :bots, only: [:create, :update, :destroy]
    resource :options, only: [:update]
    resource :controller, only: [:show], controller: "controllers"
    resources :claims, only: [:create, :update] do
      member { post :submit }
    end
    resource :no_set, only: [:create, :update, :destroy] do
      post :refuse
    end
  end

  mount ActionCable.server => "/cable"
  get "tv" => "tvs#new", :as => :tv
  post "tv" => "tvs#create"
  get "tv/:code" => "tvs#show", :as => :tv_room
  get "tv/:code/state" => "tvs#state", :as => :tv_state
  get "clock" => "clocks#show"
  post "display_preferences" => "display_preferences#create"

  get "login" => "logins#new"
  post "login" => "logins#create"
  get "login/code" => "login_codes#new", :as => :login_code
  post "login/code" => "login_codes#create"
  get "login/link/:token" => "login_links#show", :as => :login_link
  post "login/link/:token" => "login_links#create"
  post "logout" => "logins#destroy"
  get "stats" => "stats#show"
  get "account/edit" => "accounts#edit", :as => :edit_account
  get "account/delete" => "accounts#delete", :as => :delete_account
  delete "account" => "accounts#destroy", :as => :account
  patch "account" => "accounts#update"
  get "up" => "rails/health#show", :as => :rails_health_check
end
