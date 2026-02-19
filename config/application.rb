require_relative "boot"

require "rails/all"

Bundler.require(*Rails.groups)

module SnowCapCo
  class Application < Rails::Application
    config.load_defaults 7.0
    
    # Database configuration
    config.active_record.belongs_to_required_by_default = false
    
    # API configuration
    config.api_only = false
    
    # Security settings
    config.force_ssl = false
  end
end