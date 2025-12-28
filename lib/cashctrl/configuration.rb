# frozen_string_literal: true

module Cashctrl
  class Configuration
    attr_accessor :org, :api_key, :language

    def initialize
      @org = ENV.fetch("CASHCTRL_ORG", nil)
      @api_key = ENV.fetch("CASHCTRL_API_KEY", nil)
      @language = ENV.fetch("CASHCTRL_LANGUAGE", "en")
    end

    def base_url
      raise ConfigurationError, "org must be configured" if org.nil? || org.empty?

      "https://#{org}.cashctrl.com/api/v1"
    end

    def valid?
      !org.nil? && !org.empty? && !api_key.nil? && !api_key.empty?
    end

    def validate! # rubocop:disable Naming/PredicateMethod
      raise ConfigurationError, "org must be configured" if org.nil? || org.empty?
      raise ConfigurationError, "api_key must be configured" if api_key.nil? || api_key.empty?

      true
    end
  end
end
