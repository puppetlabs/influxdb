# frozen_string_literal: true

require 'spec_helper'
require 'json'
require 'support/influxdb_http'

ensure_module_defined('Puppet::Provider::InfluxdbBucket')
require 'puppet/provider/influxdb_bucket/influxdb_bucket'
require_relative '../../../../../lib/puppet_x/puppetlabs/influxdb/influxdb'

RSpec.describe Puppet::Provider::InfluxdbBucket::InfluxdbBucket do # rubocop:disable RSpec/MultipleMemoizedHelpers
  subject(:provider) { described_class.new }

  include_context 'with an InfluxDB HTTP client'

  let(:context) { instance_double('Puppet::ResourceApi::BaseContext', 'context') }

  let(:attrs) do
    {
      name: {
        type: 'String',
      },
      labels: {
        type: 'Optional[Array[String]]',
      },
      org: {
        type: 'String',
      },
      retention_rules: {
        type: 'Array',
      },
      members: {
        type: 'Optional[Array[String]]',
      },
      create_dbrp: {
        type: 'Boolean',
      },
    }
  end

  let(:bucket_response) do
    {
      'links' => {
        'self' => '/api/v2/buckets?descending=false&limit=20&offset=0',
      },
      'buckets' => [
        {
          'id' => '12345',
          'orgID' => '123',
          'type' => 'user',
          'name' => 'puppet_data',
          'links' => {
            'self' => '/api/v2/buckets/12345',
          },
          'retentionRules' => [
            {
              'type' => 'expire',
              'everySeconds' => 2_592_000,
              'shardGroupDurationSeconds' => 604_800,
            },
          ],
          'labels' => { 'links' => { 'self' => '/api/v2/labels' }, 'labels' => [] },
        },
      ],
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

  let(:dbrp_response) do
    {
      'content' => [
        {
          'id' => '1234567',
          'database' => 'puppet_data',
          'retention_policy' => 'Forever',
          'default' => true,
          'orgID' => '123',
          'bucketID' => '12345',
        },
      ],
    }
  end

  describe '#get' do # rubocop:disable RSpec/MultipleMemoizedHelpers
    # You must create a bucket during initial setup, so there will always be one returned by the provider
    context 'with bucket resources' do # rubocop:disable RSpec/MultipleMemoizedHelpers
      it 'processes resources' do
        configure_influxdb

        stub_get('/api/v2/orgs', org_response)
        stub_get('/api/v2/buckets', bucket_response)
        stub_get('/api/v2/labels', label_response)
        stub_get('/api/v2/dbrps?orgID=123', dbrp_response)
        stub_get('/api/v2/users', user_response)

        should_hash = [
          { name: 'puppet_data',
            ensure: 'present',
            use_ssl: true,
            host: 'foo.bar.com',
            port: 8086,
            token: RSpec::Puppet::Sensitive.new('puppetlabs'),
            token_file: '/root/.influxdb_token',
            org: 'puppetlabs',
            retention_rules: [{ 'type' => 'expire', 'everySeconds' => 2_592_000, 'shardGroupDurationSeconds' => 604_800 }],
            members: [],
            labels: [],
            create_dbrp: true },
        ]

        expect(provider.get(context)).to eq should_hash
      end
    end

    context 'when using the system store' do # rubocop:disable RSpec/MultipleMemoizedHelpers
      it 'configures and uses the ssl context' do
        resources = [
          { name: 'puppet_data',
            ensure: 'present',
            use_ssl: true,
            use_system_store: true,
            host: 'foo.bar.com',
            port: 8086,
            token: RSpec::Puppet::Sensitive.new('puppetlabs'),
            token_file: '/root/.influxdb_token',
            org: 'puppetlabs',
            retention_rules: [{ 'type' => 'expire', 'everySeconds' => 2_592_000, 'shardGroupDurationSeconds' => 604_800 }],
            members: [],
            labels: [],
            create_dbrp: true },
        ]

        # canonicalize will set up the include_system_store and add it to the @client_options hash
        provider.canonicalize(context, resources)
        expect(provider.instance_variable_get(:@client_options).key?(:include_system_store)).to be true
      end
    end

    context 'when not using the system store' do # rubocop:disable RSpec/MultipleMemoizedHelpers
      it 'does not configure and uses the ssl context' do
        resources = [
          { name: 'puppet_data',
            ensure: 'present',
            use_ssl: true,
            use_system_store: false,
            host: 'foo.bar.com',
            port: 8086,
            token: RSpec::Puppet::Sensitive.new('puppetlabs'),
            token_file: '/root/.influxdb_token',
            org: 'puppetlabs',
            retention_rules: [{ 'type' => 'expire', 'everySeconds' => 2_592_000, 'shardGroupDurationSeconds' => 604_800 }],
            members: [],
            labels: [],
            create_dbrp: true },
        ]

        provider.canonicalize(context, resources)
        expect(provider.instance_variable_get(:@client_options).key?(:include_system_store)).to be false
      end
    end
  end

  describe '#create' do # rubocop:disable RSpec/MultipleMemoizedHelpers
    let(:should_hash) do
      {
        name: 'puppet_data',
        org: 'puppetlabs',
      }
    end

    it 'creates resources' do
      configure_influxdb

      post_args = ['/api/v2/buckets', JSON.dump({ name: 'puppet_data', orgId: 123, retentionRules: nil })]

      provider.instance_variable_set(:@org_hash, [{ 'name' => 'puppetlabs', 'id' => 123 }])
      provider.instance_variable_set(:@bucket_hash, [{ 'name' => 'puppet_data', 'id' => 12_345 }])

      stub_get('/api/v2/buckets', bucket_response, headers: {})
      expect_post(*post_args)

      expect(context).to receive(:debug).with("Creating '#{should_hash[:name]}' with #{should_hash.inspect}")
      provider.create(context, should_hash[:name], should_hash)
    end
  end

  describe '#update' do # rubocop:disable RSpec/MultipleMemoizedHelpers
    context 'without users' do # rubocop:disable RSpec/MultipleMemoizedHelpers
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

      it 'warns about missing users' do
        configure_influxdb

        provider.instance_variable_set(
          :@bucket_hash,
          [
            {
              'name' => 'puppet_data',
              'id' => 12_345,
              'labels' => [{
                'links' => {
                  'self' => '/api/v2/labels',
                },
                'labels' => [],
                'members' => [{
                  'links' => {
                    'self' => '/api/v2/buckets/12345/members',
                  },
                  'users' => [],
                }],
              }],
            },
          ],
        )
        patch_args = ['/api/v2/buckets/12345', JSON.dump({ name: should_hash[:name], retentionRules: should_hash[:retention_rules] })]

        expect(context).to receive(:debug).with("Updating '#{should_hash[:name]}' with #{should_hash.inspect}")
        expect(context).to receive(:warning).with('Could not find user Alice')
        expect(context).to receive(:warning).with('Could not find user Bob')
        expect_patch(*patch_args)

        provider.update(context, should_hash[:name], should_hash)
      end
    end

    context 'with users' do # rubocop:disable RSpec/MultipleMemoizedHelpers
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

      it 'adds users to the bucket' do
        configure_influxdb

        provider.instance_variable_set(
          :@bucket_hash,
          [
            {
              'name' => 'puppet_data',
              'id' => 12_345,
              'labels' => [{
                'links' => {
                  'self' => '/api/v2/labels',
                },
                'labels' => [],
              }],
              'members' => [{
                'links' => {
                  'self' => '/api/v2/buckets/12345/members',
                },
                'users' => [],
              }],
            },
          ],
        )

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

        patch_args = ['/api/v2/buckets/12345', JSON.dump({ name: should_hash[:name], retentionRules: should_hash[:retention_rules] })]

        expect(context).to receive(:debug).with("Updating '#{should_hash[:name]}' with #{should_hash.inspect}")
        expect(context).not_to receive(:warning)
        expect_patch(*patch_args)
        expect_post('/api/v2/buckets/12345/members', JSON.dump({ id: '4321' }))
        expect_post('/api/v2/buckets/12345/members', JSON.dump({ id: '321' }))

        provider.update(context, should_hash[:name], should_hash)
      end
    end

    context 'without labels' do # rubocop:disable RSpec/MultipleMemoizedHelpers
      let(:should_hash) do
        {
          name: 'puppet_data',
          org: 'puppetlabs',
          labels: ['label_1', 'label_2'],
        }
      end

      it 'warns about missing labels' do
        configure_influxdb

        provider.instance_variable_set(
          :@bucket_hash,
          [
            {
              'name' => 'puppet_data',
              'id' => 12_345,
              'labels' => [{
                'links' => {
                  'self' => '/api/v2/labels',
                },
                'labels' => [],
              }],
              'members' => [{
                'links' => {
                  'self' => '/api/v2/buckets/12345/members',
                },
                'users' => [],
              }],
            },
          ],
        )

        patch_args = ['/api/v2/buckets/12345', JSON.dump({ name: should_hash[:name], retentionRules: should_hash[:retention_rules] })]

        expect(context).to receive(:debug).with("Updating '#{should_hash[:name]}' with #{should_hash.inspect}")
        expect(context).to receive(:warning).with('Could not find label label_1')
        expect(context).to receive(:warning).with('Could not find label label_2')
        expect_patch(*patch_args)

        provider.update(context, should_hash[:name], should_hash)
      end
    end

    context 'with labels' do # rubocop:disable RSpec/MultipleMemoizedHelpers
      let(:should_hash) do
        {
          name: 'puppet_data',
          org: 'puppetlabs',
          labels: ['label_1', 'label_2'],
        }
      end

      it 'adds labels to the bucket' do
        configure_influxdb

        provider.instance_variable_set(
          :@bucket_hash,
          [
            {
              'name' => 'puppet_data',
              'id' => 12_345,
              'labels' => [{
                'links' => {
                  'self' => '/api/v2/labels',
                },
                'labels' => [],
              }],
              'members' => [{
                'links' => {
                  'self' => '/api/v2/buckets/12345/members',
                },
                'users' => [],
              }],
            },
          ],
        )

        provider.instance_variable_set(
          :@label_hash,
          [
            {
              'id' => '321',
              'orgID' => '123',
              'name' => 'label_1',
            },
            {
              'id' => '3210',
              'orgID' => '123',
              'name' => 'label_2',
            },
          ],
        )

        patch_args = ['/api/v2/buckets/12345', JSON.dump({ name: should_hash[:name], retentionRules: should_hash[:retention_rules] })]

        expect(context).to receive(:debug).with("Updating '#{should_hash[:name]}' with #{should_hash.inspect}")
        expect(context).not_to receive(:warning)
        expect_patch(*patch_args)
        expect_post('/api/v2/buckets/12345/labels', JSON.dump({ labelID: '321' }))
        expect_post('/api/v2/buckets/12345/labels', JSON.dump({ labelID: '3210' }))

        provider.update(context, should_hash[:name], should_hash)
      end
    end
  end

  describe '#delete' do # rubocop:disable RSpec/MultipleMemoizedHelpers
    it 'deletes resources' do
      configure_influxdb

      provider.instance_variable_set(
        :@bucket_hash,
        [
          {
            'name' => 'puppet_data',
            'id' => 12_345,
            'labels' => {
              'links' => {
                'self' => '/api/v2/labels',
              },
              'labels' => [],
            },
            'members' => {
              'links' => {
                'self' => '/api/v2/buckets/12345/members',
              },
              'users' => [],
            },
          },
        ],
      )

      should_hash = {
        ensure: 'absent',
        name: 'puppet_data',
      }

      expect(context).to receive(:debug).with("Deleting '#{should_hash[:name]}'")
      expect_delete('/api/v2/buckets/12345')

      provider.delete(context, should_hash[:name])
    end
  end
end
