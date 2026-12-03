# frozen_string_literal: true

require 'spec_helper'
require 'puppet/type/influxdb_setup'

describe Puppet::Type.type(:influxdb_setup) do
  subject(:resource) { catalog_resource.to_ral }

  let(:catalog_resource) do
    Puppet::Resource.new(
      :influxdb_setup,
      'localhost',
      parameters: {
        host: 'localhost',
        token_file: '/tmp/influxdb-test-token',
        bucket: 'test',
        org: 'test',
        username: 'admin',
        password: 'test-password',
      },
      sensitive_parameters: [:password],
    )
  end

  it 'marks the password sensitive without a warning during runtime conversion' do
    expect(Puppet).not_to receive(:warning)
    expect(resource.property(:password).sensitive).to be true
    expect(resource.property(:password).should.unwrap).to eq('test-password')
  end

  it 'does not treat an unreadable initial password as drift' do
    expect(resource.property(:password).insync?(nil)).to be true
  end

  it 'still detects that initial setup is required' do
    expect(resource.property(:ensure).insync?(:absent)).to be false
    expect(resource.property(:ensure).insync?(:present)).to be true
  end
end
