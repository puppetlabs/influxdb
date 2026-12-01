# frozen_string_literal: true

require 'json'
require 'net/http'
require 'uri'

RSpec.shared_context 'with an InfluxDB HTTP client' do
  let(:http_client) { instance_double(Puppet::HTTP::Client) }
  let(:http_connection) { instance_double(Net::HTTP) }

  before(:each) do
    allow(Puppet.runtime).to receive(:[]).and_call_original
    allow(Puppet.runtime).to receive(:[]).with(:http).and_return(http_client)
    allow(http_client).to receive(:connect).with(influxdb_uri, options: {}).and_yield(http_connection)
  end

  def configure_influxdb
    connection_settings = {
      host: 'foo.bar.com',
      port: 8086,
      use_ssl: true,
      token: RSpec::Puppet::Sensitive.new('puppetlabs'),
      token_file: '/root/.influxdb_token',
    }
    provider.canonicalize(context, [connection_settings])
  end

  def stub_get(path, body, headers: { Authorization: 'Token puppetlabs' })
    allow(http_client).to receive(:get).with(influxdb_uri(path), headers: headers, options: {}).and_return(http_response(body))
  end

  def expect_post(path, body, response = {})
    uri = influxdb_uri(path)
    headers = hash_including('Content-Type' => 'application/json')
    allow(http_client).to receive(:post).with(uri, body, headers: headers, options: {}).and_return(http_response(response))
    expect(http_client).to receive(:post).with(uri, body, headers: headers, options: {}).once
  end

  def expect_patch(path, body)
    request = have_attributes(method: 'PATCH', path: influxdb_uri(path).to_s, body: body)
    allow(http_connection).to receive(:request).with(request).and_return(no_content_response)
    expect(http_connection).to receive(:request).with(request).once
  end

  def expect_delete(path)
    uri = influxdb_uri(path)
    allow(http_client).to receive(:delete).with(uri, headers: anything, options: {}).and_return(http_response)
    expect(http_client).to receive(:delete).with(uri, headers: anything, options: {}).once
  end

  def influxdb_uri(path = '')
    URI("https://foo.bar.com:8086#{path}")
  end

  def http_response(body = {})
    instance_double(Puppet::HTTP::Response, success?: true, body: JSON.dump(body))
  end

  def no_content_response
    response = Net::HTTPNoContent.new('1.1', '204', 'No Content')
    allow(response).to receive(:body).and_return(nil)
    response
  end
end
