# frozen_string_literal: true

module OmniauthSyncer
  # Opt-in mappings for the auth hash omniauth-ssoprovider builds from a hub login.
  #
  #   config.mappings[:admin] = OmniauthSyncer::Mappings::ADMIN
  #   config.mappings[:email_verified] = OmniauthSyncer::Mappings::EMAIL_VERIFIED
  module Mappings
    # true/false from the hub's role assertion, nil (left untouched) when the
    # auth hash has no extra.roles. The hub sends roles only from
    # /api/v1/userinfo, the strategy's default user_info_url. With
    # /oauth/userinfo or userinfo: false, strategy 0.2.0 leaves the key out, so
    # the flag is neither granted nor revoked.
    ADMIN = lambda do |auth|
      Array(AuthPath.dig(auth, 'extra.roles')).include?('admin') if AuthPath.key?(auth, 'extra.roles')
    end

    EMAIL_VERIFIED = 'extra.email_verified'
  end
end
