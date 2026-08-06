# frozen_string_literal: true

require 'zlib'

RSpec.describe Bigcommerce::Connection do
  let(:config) do
    Bigcommerce::Config.new(
      store_hash: 'store-hash',
      client_id: 'client-id',
      access_token: 'access-token'
    )
  end

  let(:stubs) { Faraday::Adapter::Test::Stubs.new }

  let(:connection) do
    described_class.build(config).tap do |conn|
      conn.builder.adapter :test, stubs
    end
  end

  let(:gzip_headers) do
    { 'Content-Type' => 'application/json', 'Content-Encoding' => 'gzip' }
  end

  def gzip(body)
    Zlib.gzip(body)
  end

  context 'when the API returns a gzipped error response' do
    let(:error_body) { '[{"status":400,"message":"Invalid request: field is required"}]' }

    before do
      stubs.get('/stores/store-hash/v2/customers') do
        [400, gzip_headers, gzip(error_body)]
      end
    end

    it 'raises with the decompressed body as the exception message' do
      expect { connection.get('customers') }.to raise_error(Bigcommerce::BadRequest) do |error|
        expect(error.message).to eq(error_body)
      end
      stubs.verify_stubbed_calls
    end
  end

  context 'when the API returns a gzipped success response' do
    let(:success_body) { '[{"id":1,"first_name":"Jane"}]' }

    before do
      stubs.get('/stores/store-hash/v2/customers') do
        [200, gzip_headers, gzip(success_body)]
      end
    end

    it 'does not raise and decompresses the body' do
      response = connection.get('customers')
      expect(response.status).to eq(200)
      expect(response.body).to eq(success_body)
      stubs.verify_stubbed_calls
    end
  end
end
