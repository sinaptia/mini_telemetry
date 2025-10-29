require_relative "lib/mini_telemetry/version"

Gem::Specification.new do |spec|
  spec.name        = "mini_telemetry"
  spec.version     = MiniTelemetry::VERSION
  spec.authors     = [ "Patricio Mac Adden" ]
  spec.email       = [ "patricio.macadden@sinaptia.dev" ]
  spec.homepage    = "https://github.com/sinaptia/mini_telemetry"
  spec.summary     = "Local APM"
  spec.description = "Local APM"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config,db,lib}/**/*", "MIT-LICENSE", "Rakefile", "README.md"]
  end

  spec.add_dependency "active_median"
  spec.add_dependency "importmap-rails"
  spec.add_dependency "rails", ">= 8.1.0"
  spec.add_dependency "stimulus-rails"
  spec.add_dependency "turbo-rails"
end
