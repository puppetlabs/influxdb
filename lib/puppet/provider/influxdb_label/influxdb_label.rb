# frozen_string_literal: true

require 'puppet/resource_api/simple_provider'
require_relative '../../../puppet_x/puppetlabs/influxdb/influxdb'

# Implementation for managing InfluxDB labels using the Resource API.
class Puppet::Provider::InfluxdbLabel::InfluxdbLabel < Puppet::ResourceApi::SimpleProvider
  include PuppetX::Puppetlabs::PuppetlabsInfluxdb
  def initialize
    @canonicalized_resources = []
    super
  end

  def canonicalize(context, resources)
    init_attrs(resources)
    resources
  rescue StandardError => e
    context.err("Error canonicalizing resources: #{e.message}")
    context.err(e.backtrace)
    nil
  end

  def get(context, names = nil) # rubocop:disable Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/MethodLength, Metrics/PerceivedComplexity
    init_auth if @auth.empty?
    org_info if @org_hash.empty?
    label_info if @label_hash.empty?

    response = influx_get('/api/v2/labels')
    ret = []

    response.each do |r|
      next unless r['labels']

      r['labels'].select { |s| names.nil? || names.include?(s['name']) }.each do |label|
        ret << {
          name: label['name'],
          use_ssl: @use_ssl,
          host: @host,
          port: @port,
          token: @token,
          token_file: @token_file,
          ensure: 'present',
          org: name_from_id(@org_hash, label['orgID']),
          properties: label['properties'],
        }
      end
    end

    ret
  rescue StandardError => e
    context.err("Error getting label state: #{e.message}")
    context.err(e.backtrace)
    nil
  end

  def create(context, name, should) # rubocop:disable Metrics/MethodLength
    context.debug("Creating '#{name}' with #{should.inspect}")

    body = {
      name: name,
      orgID: id_from_name(@org_hash, should[:org]),
      properties: should[:properties],
    }

    influx_post('/api/v2/labels', JSON.dump(body))
  rescue StandardError => e
    context.err("Error setting label state: #{e.message}")
    context.err(e.backtrace)
    nil
  end

  def update(context, name, should) # rubocop:disable Metrics/MethodLength
    context.debug("Updating '#{name}' with #{should.inspect}")

    label_id = id_from_name(@label_hash, name)
    body = {
      name: name,
      properties: should[:properties],
    }

    influx_patch("/api/v2/labels/#{label_id}", JSON.dump(body))
  rescue StandardError => e
    context.err("Error updating label state: #{e.message}")
    context.err(e.backtrace)
    nil
  end

  def delete(context, name)
    context.debug("Deleting '#{name}'")

    label_id = id_from_name(@label_hash, name)
    influx_delete("/api/v2/labels/#{label_id}")
  end
rescue StandardError => e
  context.err("Error deleting label state: #{e.message}")
  context.err(e.backtrace)
  nil
end
