# frozen_string_literal: true

require 'spec_helper'
require 'json'
require 'support/influxdb_http'

ensure_module_defined('Puppet::Provider::InfluxdbOrg')
require 'puppet/provider/influxdb_org/influxdb_org'
require_relative '../../../../../lib/puppet_x/puppetlabs/influxdb/influxdb'

RSpec.describe Puppet::Provider::InfluxdbOrg::InfluxdbOrg do
  subject(:provider) { described_class.new }

  include_context 'with an InfluxDB HTTP client'

  let(:context) { instance_double('Puppet::ResourceApi::BaseContext', 'context') }

  let(:attrs) do
    {
      name: {
        type: 'String',
      },
      members: {
        type: 'Optional[Array[String]]',
      },
      description: {
        type: 'Optional[String]',
      },
    }
  end

  let(:org_response) do
    {
      'links' => {
        'self' => '/api/v2/orgs',
      },
      'orgs' => [
        {
          'id' => '123',
          'name' => 'puppetlabs',
          'links' => {
            'self' => '/api/v2/orgs/123',
          },
        },
      ],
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
            'self' => '/api/v2/users/123456',
          },
          'id' => '123456',
          'name' => 'admin',
          'status' => 'active',
        },
      ],
    }
  end

  describe '#get' do
    it 'processes resources' do
      configure_influxdb

      stub_get('/api/v2/orgs', org_response)
      stub_get('/api/v2/users', user_response)

      should_hash = [
        {
          name: 'puppetlabs',
          ensure: 'present',
          use_ssl: true,
          host: 'foo.bar.com',
          port: 8086,
          token: RSpec::Puppet::Sensitive.new('puppetlabs'),
          token_file: '/root/.influxdb_token',
          description: nil,
          members: [],
        },
      ]

      expect(provider.get(context)).to eq should_hash
    end

    context 'when using the system store' do
      it 'configures and uses the ssl context' do
        resources = [
          {
            name: 'puppetlabs',
            ensure: 'present',
            use_ssl: true,
            use_system_store: true,
            host: 'foo.bar.com',
            port: 8086,
            token: RSpec::Puppet::Sensitive.new('puppetlabs'),
            token_file: '/root/.influxdb_token',
            description: nil,
            members: [],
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
            name: 'puppetlabs',
            ensure: 'present',
            use_ssl: true,
            use_system_store: false,
            ca_bundle: '/not/a/file',
            host: 'foo.bar.com',
            port: 8086,
            token: RSpec::Puppet::Sensitive.new('puppetlabs'),
            token_file: '/root/.influxdb_token',
            description: nil,
            members: [],
          },
        ]

        provider.canonicalize(context, resources)
        expect(provider.instance_variable_get(:@client_options).key?(:include_system_store)).to be false
      end
    end
  end

  describe '#create' do
    let(:should_hash) do
      {
        name: 'puppetlabs',
        description: nil,
      }
    end

    it 'creates resources' do
      configure_influxdb

      post_args = ['/api/v2/orgs', JSON.dump(should_hash)]

      expect_post(*post_args)
      expect(context).to receive(:debug).with("Creating '#{should_hash[:name]}' with #{should_hash.inspect}")

      provider.create(context, should_hash[:name], should_hash)
    end
  end

  describe '#update' do
    context 'with users' do
      let(:should_hash) do
        {
          name: 'puppetlabs',
          description: 'A new description',
          members: ['Alice', 'Bob'],
        }
      end

      it 'adds users to the org' do
        configure_influxdb

        provider.instance_variable_set(:@org_hash, [{ 'name' => 'puppetlabs', 'id' => 123 }])
        provider.instance_variable_set(
          :@user_map,
          [
            {
              'links' => {
                'self' => '/api/v2/users/321',
              },
              'id' => '321',
              'name' => 'Bob',
              'status' => 'active',
            },
            {
              'links' => {
                'self' => '/api/v2/users/4321',
              },
              'id' => '4321',
              'name' => 'Alice',
              'status' => 'active',
            },
          ],
        )

        patch_args = ['/api/v2/orgs/123', JSON.dump(description: 'A new description')]

        expect(context).to receive(:debug).with("Updating '#{should_hash[:name]}' with #{should_hash.inspect}")
        expect(context).not_to receive(:warning)

        expect_patch(*patch_args)
        expect_post('/api/v2/orgs/123/members', JSON.dump({ name: 'Alice', id: '4321' }))
        expect_post('/api/v2/orgs/123/members', JSON.dump({ name: 'Bob', id: '321' }))

        provider.update(context, should_hash[:name], should_hash)
      end
    end

    context 'without users' do
      let(:should_hash) do
        {
          name: 'puppetlabs',
          members: ['Alice', 'Bob'],
        }
      end

      it 'warns about missing users' do
        configure_influxdb

        provider.instance_variable_set(:@org_hash, [{ 'name' => 'puppetlabs', 'id' => 123 }])
        patch_args = ['/api/v2/orgs/123', JSON.dump({ description: nil })]

        expect(context).to receive(:debug).with("Updating '#{should_hash[:name]}' with #{should_hash.inspect}")
        expect(context).to receive(:warning).with('Could not find user Alice')
        expect(context).to receive(:warning).with('Could not find user Bob')
        expect_patch(*patch_args)

        provider.update(context, should_hash[:name], should_hash)
      end
    end

    context 'with the admin user' do
      let(:should_hash) do
        {
          name: 'puppetlabs',
          members: ['admin'],
        }
      end

      it 'does not add the admin user' do
        configure_influxdb

        provider.instance_variable_set(:@org_hash, [{ 'name' => 'puppetlabs', 'id' => 123 }])
        patch_args = ['/api/v2/orgs/123', JSON.dump({ description: nil })]

        expect(context).to receive(:debug).with("Updating '#{should_hash[:name]}' with #{should_hash.inspect}")
        expect(context).to receive(:warning).with('Unable to add the admin user.  Please remove it from your members[] entry.')
        expect_patch(*patch_args)
        expect(http_client).not_to receive(:post)

        provider.update(context, should_hash[:name], should_hash)
      end
    end
  end

  describe '#delete' do
    it 'deletes resources' do
      configure_influxdb

      provider.instance_variable_set(:@org_hash, [{ 'name' => 'puppetlabs', 'id' => 123 }])

      should_hash = {
        ensure: 'absent',
        name: 'puppetlabs',
      }

      expect(context).to receive(:debug).with("Deleting '#{should_hash[:name]}'")
      expect_delete('/api/v2/orgs/123')

      provider.delete(context, should_hash[:name])
    end
  end
end
