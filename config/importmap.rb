pin "@hotwired/turbo-rails", to: "turbo.min.js", preload: true
pin "@hotwired/stimulus", to: "stimulus.min.js", preload: true
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js", preload: true
pin "@stimulus-components/auto-submit", to: "https://ga.jspm.io/npm:@stimulus-components/auto-submit@6.0.0/dist/stimulus-auto-submit.mjs"

pin "application", to: "mini_telemetry/application.js", preload: true
pin_all_from MiniTelemetry::Engine.root.join("app/javascript/mini_telemetry/controllers"), under: "controllers", to: "mini_telemetry/controllers"
