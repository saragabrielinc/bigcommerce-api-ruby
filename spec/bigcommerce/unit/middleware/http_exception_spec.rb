# frozen_string_literal: true

RSpec.describe Bigcommerce::Middleware::HttpException do
  let(:env) { Hashie::Mash.new(status: status, body: body, response_headers: {}) }
  let(:status) { 200 }
  let(:body) { 'Valid' }

  let(:app) do
    lambda do |_env|
      response = Faraday::Response.new
      allow(response).to receive(:on_complete).and_yield(env)
      response
    end
  end

  before do
    @e = Bigcommerce::Middleware::HttpException.new(app)
  end

  it 'should check for an error on all responses' do
    expect(@e).to receive(:throw_http_exception!).with(200, env)
    @e.call(env)
  end

  context 'when valid response' do
    it 'should not raise an error' do
      expect { @e.call(env) }.not_to raise_error
    end
  end

  context 'when invalid response' do
    let(:status) { 404 }
    let(:body) { 'Error' }

    it 'should throw an exception' do
      expect { @e.call(env) }.to raise_exception(Bigcommerce::NotFound)
    end
  end
end
