# frozen_string_literal: true

require 'spec_helper'
require 'json'
require 'support/influxdb_http'

ensure_module_defined('Puppet::Provider::InfluxdbUser')
require 'puppet/provider/influxdb_user/influxdb_user'
require_relative '../../../../../lib/puppet_x/puppetlabs/influxdb/influxdb'

RSpec.describe Puppet::Provider::InfluxdbUser::InfluxdbUser do
  subject(:provider) { described_class.new }

  include_context 'with an InfluxDB HTTP client'

  let(:context) { instance_double('Puppet::ResourceApi::BaseContext', 'context') }

  let(:attrs) do
    {
      name: {
        type: 'String',
      },
      password: {
        type: 'Optional[Sensitive[String]]',
      },
      status: {
        type: 'Enum[active, inactive]',
      },
    }
  end

  let(:user_response) do
    {
      'links' => {
        'self' => '/api/v2/users',
      },
      'users' => [
        {
          'links' => {
            'self' => '/api/v2/users/123',
          },
          'id' => '123',
          'name' => 'Bob',
          'status' => 'active',
        },
      ],
    }
  end

  describe '#get' do
    it 'processes resources' do
      configure_influxdb

      stub_get('/api/v2/users', user_response)

      should_hash = [
        {
          use_ssl: true,
          host: 'foo.bar.com',
          port: 8086,
          token: RSpec::Puppet::Sensitive.new('puppetlabs'),
          token_file: '/root/.influxdb_token',
          name: 'Bob',
          ensure: 'present',
          status: 'active',
        },
      ]

      expect(provider.get(context)).to eq should_hash
    end

    context 'when using the system store' do
      it 'configures and uses the ssl context' do
        resources = [
          {
            use_ssl: true,
            use_system_store: true,
            host: 'foo.bar.com',
            port: 8086,
            token: RSpec::Puppet::Sensitive.new('puppetlabs'),
            token_file: '/root/.influxdb_token',
            name: 'Bob',
            ensure: 'present',
            status: 'active',
          },
        ]

        # canonicalize will set up the include_system_store and add it to the @client_options hash
        provider.canonicalize(context, resources)
        expect(provider.instance_variable_get(:@client_options).key?(:include_system_store)).to be true
      end
    end

    context 'when not using the system store' do
      it 'does not configure and uses the ssl context' do
        resources = [
          {
            use_ssl: true,
            use_system_store: false,
            host: 'foo.bar.com',
            port: 8086,
            token: RSpec::Puppet::Sensitive.new('puppetlabs'),
            token_file: '/root/.influxdb_token',
            name: 'Bob',
            ensure: 'present',
            status: 'active',
          },
        ]

        provider.canonicalize(context, resources)
        expect(provider.instance_variable_get(:@client_options).key?(:include_system_store)).to be false
      end
    end
  end

  describe '#create' do
    it 'creates users' do
      configure_influxdb

      should_hash = {
        name: 'Bob',
        ensure: 'present',
        status: 'active',
      }

      post_args = ['/api/v2/users', JSON.dump({ name: 'Bob' })]

      expect_post(*post_args)

      expect(context).to receive(:debug).with("Creating '#{should_hash[:name]}' with #{should_hash.inspect}")
      provider.create(context, should_hash[:name], should_hash)
    end
  end

  describe '#update' do
    let(:should_hash) do
      {
        name: 'puppet_data',
        org: 'puppetlabs',
        members: ['Alice', 'Bob'],
        retention_rules: [{
          type: 'expire',
          everySeconds: 2_592_000,
          shardGroupDurationSeconds: 604_800,
        }],
      }
    end

    it 'updates users' do
      configure_influxdb

      should_hash = {
        name: 'Bob',
        ensure: 'present',
        status: 'inactive',
      }

      provider.instance_variable_set(
        :@user_map,
        [
          {
            'links' => {
              'self' => '/api/v2/users/123',
            },
            'id' => '123',
            'name' => 'Bob',
            'status' => 'active',
          },
        ],
      )

      patch_args = ['/api/v2/users/123', JSON.dump({ name: should_hash[:name], status: should_hash[:status] })]

      expect(context).to receive(:debug).with("Updating '#{should_hash[:name]}' with #{should_hash.inspect}")
      expect_patch(*patch_args)

      provider.update(context, should_hash[:name], should_hash)
    end
  end

  describe '#delete' do
    it 'deletes resources' do
      configure_influxdb

      should_hash = {
        name: 'Bob',
        ensure: 'present',
        status: 'inactive',
      }

      provider.instance_variable_set(
        :@user_map,
        [
          {
            'links' => {
              'self' => '/api/v2/users/123',
            },
            'id' => '123',
            'name' => 'Bob',
            'status' => 'active',
          },
        ],
      )

      expect(context).to receive(:debug).with("Deleting '#{should_hash[:name]}'")
      expect_delete('/api/v2/users/123')

      provider.delete(context, should_hash[:name])
    end
  end
end
