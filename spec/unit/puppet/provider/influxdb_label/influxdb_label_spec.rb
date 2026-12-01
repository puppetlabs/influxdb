# frozen_string_literal: true

require 'spec_helper'
require 'json'
require 'support/influxdb_http'

ensure_module_defined('Puppet::Provider::InfluxdbLabel')
require 'puppet/provider/influxdb_label/influxdb_label'
require_relative '../../../../../lib/puppet_x/puppetlabs/influxdb/influxdb'

RSpec.describe Puppet::Provider::InfluxdbLabel::InfluxdbLabel do
  subject(:provider) { described_class.new }

  include_context 'with an InfluxDB HTTP client'

  let(:context) { instance_double('Puppet::ResourceApi::BaseContext', 'context') }

  let(:attrs) do
    {
      name: {
        type: 'String',
      },
      org: {
        type: 'String',
      },
      properties: {
        type: 'Optional[Hash]',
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

  let(:label_response) do
    {
      'links' => {
        'self' => '/api/v2/labels',
      },
      'labels' => [
        {
          'id' => '1234',
          'orgID' => '123',
          'name' => 'puppetlabs/influxdb',
          'links' => {
            'self' => '/api/v2/labels/1234',
          },
        },
      ],
    }
  end

  let(:user_response) do
    [{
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
    }]
  end

  describe '#get' do
    it 'processes resources' do
      configure_influxdb

      stub_get('/api/v2/orgs', org_response)
      stub_get('/api/v2/labels', label_response)

      should_hash = [
        {
          name: 'puppetlabs/influxdb',
          ensure: 'present',
          use_ssl: true,
          host: 'foo.bar.com',
          port: 8086,
          token: RSpec::Puppet::Sensitive.new('puppetlabs'),
          token_file: '/root/.influxdb_token',
          org: 'puppetlabs',
          properties: nil,
        },
      ]

      expect(provider.get(context)).to eq should_hash
    end

    context 'when using the system store' do
      it 'configures and uses the ssl context' do
        resources = [
          {
            name: 'puppetlabs/influxdb',
            ensure: 'present',
            use_ssl: true,
            use_system_store: true,
            host: 'foo.bar.com',
            port: 8086,
            token: RSpec::Puppet::Sensitive.new('puppetlabs'),
            token_file: '/root/.influxdb_token',
            org: 'puppetlabs',
            properties: nil,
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
            name: 'puppetlabs/influxdb',
            ensure: 'present',
            use_ssl: true,
            use_system_store: false,
            ca_bundle: '/not/a/file',
            host: 'foo.bar.com',
            port: 8086,
            token: RSpec::Puppet::Sensitive.new('puppetlabs'),
            token_file: '/root/.influxdb_token',
            org: 'puppetlabs',
            properties: nil,
          },
        ]

        provider.canonicalize(context, resources)
        expect(provider.instance_variable_get(:@client_options).key?(:include_system_store)).to be false
      end
    end
  end

  describe '#create' do # rubocop:disable RSpec/MultipleMemoizedHelpers
    let(:should_hash) do
      {
        name: 'puppetlabs/influxdb',
        org: 'puppetlabs',
        properties: {
          description: 'A Puppet label',
        },
      }
    end

    it 'creates resources' do
      configure_influxdb

      post_args = [
        '/api/v2/labels',
        JSON.dump(
          { name: 'puppetlabs/influxdb', orgID: 123, properties: { description: 'A Puppet label' } },
        ),
      ]
      provider.instance_variable_set(:@org_hash, [{ 'name' => 'puppetlabs', 'id' => 123 }])

      expect_post(*post_args)
      expect(context).to receive(:debug).with("Creating '#{should_hash[:name]}' with #{should_hash.inspect}")

      provider.create(context, should_hash[:name], should_hash)
    end
  end

  describe '#update' do # rubocop:disable RSpec/MultipleMemoizedHelpers
    let(:should_hash) do
      {
        name: 'puppetlabs/influxdb',
        org: 'puppetlabs',
        properties: {
          description: 'A different description',
        },
      }
    end

    it 'updates resources' do
      configure_influxdb

      provider.instance_variable_set(
        :@label_hash,
        [{ 'id' => '321', 'orgID' => '123', 'name' => 'puppetlabs/influxdb' }],
      )

      patch_args = ['/api/v2/labels/321', JSON.dump({ name: should_hash[:name], properties: { description: 'A different description' } })]

      expect(context).to receive(:debug).with("Updating '#{should_hash[:name]}' with #{should_hash.inspect}")
      expect_patch(*patch_args)

      provider.update(context, should_hash[:name], should_hash)
    end
  end

  describe '#delete' do
    it 'deletes resources' do
      configure_influxdb

      provider.instance_variable_set(
        :@label_hash,
        [{ 'id' => '321', 'orgID' => '123', 'name' => 'puppetlabs/influxdb' }],
      )

      should_hash = {
        ensure: 'absent',
        name: 'puppetlabs/influxdb',
      }

      expect(context).to receive(:debug).with("Deleting '#{should_hash[:name]}'")
      expect_delete('/api/v2/labels/321')

      provider.delete(context, should_hash[:name])
    end
  end
end
