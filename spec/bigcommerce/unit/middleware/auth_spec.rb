# frozen_string_literal: true

require 'securerandom'

RSpec.describe Bigcommerce::Middleware::Auth do
  let(:client_id) { SecureRandom.uuid }
  let(:client_token) { SecureRandom.uuid }

  let(:config_options) do
    Bigcommerce::Config.new(
      client_id: client_id,
      access_token: client_token
    )
  end

  let(:app) { double(:app) }

  let(:api) { Bigcommerce::Middleware::Auth.new(app, config_options) }

  let(:env) { Faraday::Env.new(request_headers: Faraday::Utils::Headers.new) }

  it 'sets the X-Auth-Client and X-Auth-Token headers' do
    expect(app).to receive(:call) do |env|
      expect(env.request_headers['X-Auth-Client']).to eq(client_id)
      expect(env.request_headers['X-Auth-Token']).to eq(client_token)
    end

    api.call(env)
  end

  context 'when using broken hash access' do
    let(:broken_middleware) do
      Class.new(Bigcommerce::Middleware::Auth) do
        X_AUTH_CLIENT_HEADER = 'X-Auth-Client'
        X_AUTH_TOKEN_HEADER = 'X-Auth-Token'

        def call(env)
          env[:request_headers][X_AUTH_CLIENT_HEADER] = @options[:not_client_id]
          env[:request_headers][X_AUTH_TOKEN_HEADER]  = @options[:not_access_token]
          @app.call(env)
        end
      end.new(app, config_options)
    end

    it 'fails to set the headers' do
      expect(app).to receive(:call) do |env|
        expect(env.request_headers['X-Auth-Client']).to be_nil
        expect(env.request_headers['X-Auth-Token']).to be_nil
      end

      broken_middleware.call(env)
    end
  end
end
