# frozen_string_literal: true

require 'spec_helper'
require 'json'
require 'tmpdir'
require 'support/influxdb_http'

ensure_module_defined('Puppet::Provider::InfluxdbSetup')
require 'puppet/provider/influxdb_setup/influxdb_setup'
require_relative '../../../../../lib/puppet_x/puppetlabs/influxdb/influxdb'

RSpec.describe Puppet::Provider::InfluxdbSetup::InfluxdbSetup do
  subject(:provider) { described_class.new }

  include_context 'with an InfluxDB HTTP client'

  let(:context) { instance_double('Puppet::ResourceApi::BaseContext', 'context') }

  let(:attrs) do
    {
      name: {
        type: 'String',
      },
      is_setup: {
        type: 'Boolean',
      },
      manage_setup: {
        type: 'Boolean',
      },
    }
  end

  describe '#get' do
    context 'when not setup' do
      it 'processes resources' do
        configure_influxdb
        stub_get('/api/v2/setup', { 'allowed' => true }, headers: {})

        expect(provider.get(context)[0][:ensure]).to eq 'absent'
      end
    end

    context 'when setup' do
      it 'processes resources' do
        configure_influxdb
        stub_get('/api/v2/setup', { 'allowed' => false }, headers: {})

        expect(provider.get(context)[0][:ensure]).to eq 'present'
      end
    end

    context 'when using the system store' do
      it 'configures and uses the ssl context' do
        resources = [{
          use_ssl: true,
          use_system_store: true,
          host: 'foo.bar.com',
          port: 8086,
          token: RSpec::Puppet::Sensitive.new('puppetlabs'),
          bucket: 'puppet',
          org: 'puppetlabs',
          username: 'admin',
          password: RSpec::Puppet::Sensitive.new('puppetlabs'),
          token_file: '/tmp/foo',
          ensure: 'present',
        }]

        # canonicalize will set up the include_system_store and add it to the @client_options hash
        provider.canonicalize(context, resources)
        expect(provider.instance_variable_get(:@client_options).key?(:include_system_store)).to be true
      end
    end

    context 'when not using the system store' do
      it 'does not configure and uses the ssl context' do
        resources = [{
          use_ssl: true,
          use_system_store: false,
          host: 'foo.bar.com',
          port: 8086,
          token: RSpec::Puppet::Sensitive.new('puppetlabs'),
          bucket: 'puppet',
          org: 'puppetlabs',
          username: 'admin',
          password: RSpec::Puppet::Sensitive.new('puppetlabs'),
          token_file: '/tmp/foo',
          ensure: 'present',
        }]

        provider.canonicalize(context, resources)
        expect(provider.instance_variable_get(:@client_options).key?(:include_system_store)).to be false
      end
    end
  end

  describe '#create' do
    it 'creates resources' do
      configure_influxdb

      Dir.mktmpdir do |dir|
        token_file = "#{dir}/influxdb_token"
        should = {
          use_ssl: true,
          host: 'foo.bar.com',
          port: 8086,
          token: RSpec::Puppet::Sensitive.new('puppetlabs'),
          bucket: 'puppet',
          org: 'puppetlabs',
          username: 'admin',
          password: RSpec::Puppet::Sensitive.new('puppetlabs'),
          token_file: token_file,
          ensure: 'present',
        }
        should_unwrapped = {
          bucket: 'puppet',
          org: 'puppetlabs',
          username: 'admin',
          password: 'puppetlabs',
        }

        expect_post('/api/v2/setup', JSON.dump(should_unwrapped), { 'auth' => { 'token' => 'token' } })
        expect(context).to receive(:debug).with("Creating '/api/v2/setup' with #{should}")

        provider.create(context, '/api/v2/setup', should)

        expect(File.read(token_file)).to eq('token')
      end
    end
  end

  describe '#update' do
    it 'does nothing' do
      expect(context).to receive(:warning).with('Unable to update setup resource')
      provider.update(context, nil, nil)
    end
  end

  describe '#delete' do
    it 'does nothing' do
      expect(context).to receive(:warning).with('Unable to delete setup resource')
      provider.delete(context, nil)
    end
  end
end
