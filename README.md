# MiniTelemetry

A lightweight Application Performance Monitoring (APM) and error tracking solution for Ruby on Rails applications. It's built on top of [ActiveSupport::Notifications](https://api.rubyonrails.org/classes/ActiveSupport/Notifications.html) and [ActiveSupport::ErrorReporter](https://api.rubyonrails.org/classes/ActiveSupport/ErrorReporter.html).

## Installation

Add this line to your application's Gemfile:

```ruby
gem "mini_telemetry"
```

And then execute:

```bash
$ bundle
```

To copy and migrate MiniTelemetry's migrations, run:

```bash
$ rails mini_telemetry:install:migrations db:migrate
```

And then mount the engine in your `config/routes.rb`:

```ruby
Rails.application.routes.draw do
  # ...

  mount MiniTelemetry::Engine, at: "/telemetry"
end
```

Now you should be able to browse to `/telemetry` and see all your application events, errors, and performance insights.

### Authentication and authorization

MiniTelemetry leaves authentication and authorization to the user. If no authentication is enforced, `/telemetry` will be available to everyone.

To enforce authentication, you can use route [constraints](https://guides.rubyonrails.org/routing.html#advanced-constraints), or set up a HTTP Basic auth middleware.

For example, if you're using devise, you can do this:

```ruby
# config/routes.rb
authenticate :user do
  mount MiniTelemetry::Engine, at: "/telemetry"
end
```

See more examples [here](https://github.com/heartcombo/devise/wiki/How-To%3A-Define-resource-actions-that-require-authentication-using-routes.rb).

However, if you're using Rails' default authentication generator, or an authentication solution that doesn't provide constraints, you need to roll out your own solution:

```ruby
# config/routes.rb
constraints ->(request) { Constraints::Auth.authenticated?(request) } do
  mount MiniTelemetry::Engine, at: "/telemetry"
end

# lib/constraints/auth.rb
class Constraints::Auth
  def self.authenticated?(request)
    cookies = ActionDispatch::Cookies::CookieJar.build(request, request.cookies)

    Session.find_by id: cookies.signed[:session_id]
  end
end
```

You can also set up a HTTP Basic auth middleware in the engine:

```ruby
# config/initializers/mini_telemetry.rb
MiniTelemetry::Engine.middleware.use(Rack::Auth::Basic) do |username, password|
  ActiveSupport::SecurityUtils.secure_compare(Rails.application.credentials.mini_telemetry_username, username) &
    ActiveSupport::SecurityUtils.secure_compare(Rails.application.credentials.mini_telemetry_password, password)
end
```

## Slow events detection

MiniTelemetry automatically identifies slow events in your application by comparing event durations against configurable thresholds. This helps you quickly identify performance bottlenecks.

When events are recorded, MiniTelemetry checks their duration against defined thresholds:

- **Events**: Each event is marked as slow if its duration exceeds the threshold for its event type
- **Aggregated metrics**: For identifiers (grouped events), the MiniTelemetry calculates the P95 duration and marks the identifier as slow if this percentile exceeds the threshold

### Default thresholds

By default, MiniTelemetry uses the following thresholds (in milliseconds):

```ruby
{
  "process_action.action_controller" => 500.0,  # HTTP requests
  "sql.active_record" => 100.0                  # Database queries
}
```

This means:
- HTTP requests taking longer than 500ms are considered slow
- Database queries taking longer than 100ms are considered slow

### Configuring thresholds

You can customize these thresholds in an initializer:

```ruby
# config/initializers/mini_telemetry.rb
MiniTelemetry.slow_thresholds = {
  "process_action.action_controller" => 1000.0,  # 1 second for HTTP requests
  "sql.active_record" => 50.0,                   # 50ms for database queries
  "perform.active_job" => 5000.0                 # 5 seconds for background jobs
}
```

You can add thresholds for any event type that MiniTelemetry tracks. Events without a defined threshold won't be marked as slow.

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/sinaptia/mini_telemetry.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
