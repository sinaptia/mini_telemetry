MiniTelemetry::Engine.routes.draw do
  resources :errors, only: %i[index show] do
    member do
      put :resolve
    end

    resources :occurrences, only: %i[index show]
  end
  resources :events, only: %i[index show]
  resources :identifiers, path: :performance, only: %i[index show] do
    resources :metrics, only: %i[show]
  end

  root "events#index"
end
