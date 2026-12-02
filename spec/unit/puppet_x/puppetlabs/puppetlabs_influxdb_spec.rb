# frozen_string_literal: true

require 'spec_helper'
require 'open3'
require 'rbconfig'
require_relative '../../../../lib/puppet_x/puppetlabs/influxdb/influxdb'

RSpec.describe PuppetX::Puppetlabs::PuppetlabsInfluxdb do
  subject(:settings) { described_class }

  around(:each) do |example|
    original_values = {}
    [:@host, :@token_file].each do |variable|
      original_values[variable] = if settings.instance_variable_defined?(variable)
                                    [:defined, settings.instance_variable_get(variable)]
                                  else
                                    [:undefined]
                                  end
      settings.remove_instance_variable(variable) if settings.instance_variable_defined?(variable)
    end

    begin
      example.run
    ensure
      original_values.each do |variable, state|
        if state.first == :defined
          settings.instance_variable_set(variable, state.last)
        elsif settings.instance_variable_defined?(variable)
          settings.remove_instance_variable(variable)
        end
      end
    end
  end

  it 'does not query Facter when the provider library is loaded' do
    script = <<~'RUBY'
      require 'puppet'
      require 'puppet/http'
      require 'facter'

      calls = []
      Facter.singleton_class.prepend(Module.new do
        define_method(:value) do |*arguments|
          calls << arguments
          nil
        end
      end)

      require File.expand_path('lib/puppet_x/puppetlabs/influxdb/influxdb.rb', Dir.pwd)

      abort "Facter was queried during load: #{calls.inspect}" unless calls.empty?
    RUBY

    _stdout, stderr, status = Open3.capture3(RbConfig.ruby, '-e', script)

    expect(status).to be_success, stderr
  end

  it 'lazily reads and caches the host from the networking fact' do
    expect(Facter).to receive(:value).with(:networking).once.and_return('fqdn' => 'db.example.test')

    expect(settings.host).to eq('db.example.test')
    expect(settings.host).to eq('db.example.test')
  end

  it 'uses the root token file for root' do
    allow(Facter).to receive(:value).with('identity').and_return('user' => 'root')

    expect(settings.token_file).to eq('/root/.influxdb_token')
  end

  it 'uses the user home directory for the token file' do
    allow(Facter).to receive(:value).with('identity').and_return('user' => 'alice')

    expect(settings.token_file).to eq('/home/alice/.influxdb_token')
  end

  it 'uses explicitly configured values without querying Facter' do
    expect(Facter).not_to receive(:value)

    settings.host = 'custom.example.test'
    settings.token_file = '/etc/influxdb/token'

    expect(settings.host).to eq('custom.example.test')
    expect(settings.token_file).to eq('/etc/influxdb/token')
  end

  it 'applies Facter defaults when a provider resource omits host and token_file' do
    allow(Facter).to receive(:value).with(:networking).and_return('fqdn' => 'db.example.test')
    allow(Facter).to receive(:value).with('identity').and_return('user' => 'alice')
    provider = Class.new { include PuppetX::Puppetlabs::PuppetlabsInfluxdb }.new

    provider.init_attrs([{}])

    expect(provider.instance_variable_get(:@host)).to eq('db.example.test')
    expect(provider.instance_variable_get(:@token_file)).to eq('/home/alice/.influxdb_token')
  end
end
