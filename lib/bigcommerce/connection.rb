# frozen_string_literal: true

module Bigcommerce
  module Connection
    LEGACY_AUTH_MODE = 'legacy'
    HEADERS = {
      'accept' => 'application/json',
      'content-type' => 'application/json',
      'user-agent' => 'bigcommerce-api-ruby',
      'accept-encoding' => 'gzip'
    }.freeze

    def self.build(config)
      ssl_options = config.ssl || {}
      Faraday.new(url: config.api_url, ssl: ssl_options) do |conn|
        # HttpException must be registered before :gzip so it sits outside it in
        # the stack and raises with the decompressed response body
        conn.use Bigcommerce::Middleware::HttpException
        conn.request :json
        conn.request :gzip
        conn.headers = HEADERS
        if config.auth == LEGACY_AUTH_MODE
          conn.request :authorization, :basic, config.username, config.api_key
        else
          conn.use Bigcommerce::Middleware::Auth, config
        end
        conn.adapter Faraday.default_adapter
      end
    end
  end
end
