# frozen_string_literal: true

require 'singleton'
require 'serverspec'
require 'puppetlabs_spec_helper/module_spec_helper'

class Helper
  include Singleton
  include PuppetLitmus
end

RSpec.configure do |c|
  c.mock_with :rspec
  c.before :suite do
    # Download the plugins to ensure resources
    Helper.instance.run_shell('/opt/puppetlabs/bin/puppet plugin download')
  end
end
