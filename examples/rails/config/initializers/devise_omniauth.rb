# frozen_string_literal: true

# Inside Devise.setup in config/initializers/devise.rb. Needs omniauth-ssoprovider 0.2.0 or later.
Devise.setup do |config|
  config.omniauth :ssoprovider, ENV.fetch('SSO_CLIENT_ID'), ENV.fetch('SSO_CLIENT_SECRET'),
                  client_options: { site: ENV.fetch('SSO_HUB_URL') }
end
