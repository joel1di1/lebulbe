require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Lebulbe
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    config.time_zone = "Europe/Paris"
    config.i18n.default_locale = :fr
    config.i18n.available_locales = [ :fr, :en ]

    # Endpoint d'upload direct navigateur → api.video (delegated upload).
    # Surchargé en test pour pointer vers un stub local (cf. config/routes.rb).
    config.x.api_video.upload_url = "https://ws.api.video/upload"
    # config.eager_load_paths << Rails.root.join("extras")

    config.generators do |g|
      g.template_engine :slim
      g.test_framework :rspec,
        fixtures: true,
        view_specs: false,
        helper_specs: false,
        routing_specs: false
    end
  end
end
