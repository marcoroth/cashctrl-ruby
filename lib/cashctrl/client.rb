# frozen_string_literal: true

require "faraday"
require "json"

module Cashctrl
  class Client
    attr_reader :config

    def initialize(org: nil, api_key: nil, language: "en")
      @config = Configuration.new
      @config.org = org
      @config.api_key = api_key
      @config.language = language
    end

    def connection
      @connection ||= build_connection
    end

    def get(path, params = {})
      params = params.merge(lang: config.language) if config.language
      response = connection.get(path, params)
      handle_response(response)
    end

    def post(path, params = {})
      params = params.merge(lang: config.language) if config.language
      response = connection.post(path, params)
      handle_response(response)
    end

    def get_raw(path, params = {})
      params = params.merge(lang: config.language) if config.language
      response = raw_connection.get(path, params)
      handle_raw_response(response)
    end

    def accounts
      Resources::Account.new(self)
    end

    def account_categories
      Resources::Account::Category.new(self)
    end

    def account_cost_centers
      Resources::Account::CostCenter.new(self)
    end

    def bank_accounts
      Resources::Account::Bank.new(self)
    end

    def currencies
      Resources::Currency.new(self)
    end

    def custom_fields
      Resources::CustomField.new(self)
    end

    def files
      Resources::CashctrlFile.new(self)
    end

    def file_categories
      Resources::CashctrlFile::Category.new(self)
    end

    def fiscal_periods
      Resources::FiscalPeriod.new(self)
    end

    def inventory_articles
      Resources::Inventory::Article.new(self)
    end

    def inventory_assets
      Resources::Inventory::Asset.new(self)
    end

    def inventory_units
      Resources::Inventory::Unit.new(self)
    end

    def journal_entries
      Resources::Journal.new(self)
    end

    def locations
      Resources::Location.new(self)
    end

    def orders
      Resources::Order.new(self)
    end

    def order_categories
      Resources::Order::Category.new(self)
    end

    def order_documents
      Resources::Order::Document.new(self)
    end

    def persons
      Resources::Person.new(self)
    end

    def person_categories
      Resources::Person::Category.new(self)
    end

    def person_titles
      Resources::Person::Title.new(self)
    end

    def reports
      Resources::Report.new(self)
    end

    def roundings
      Resources::Rounding.new(self)
    end

    def sequence_numbers
      Resources::SequenceNumber.new(self)
    end

    def settings
      Resources::Setting.new(self)
    end

    def taxes
      Resources::Tax.new(self)
    end

    def texts
      Resources::Text.new(self)
    end

    private

    def build_connection
      config.validate!

      Faraday.new(url: config.base_url) do |f|
        f.request :url_encoded
        f.request :authorization, :basic, config.api_key, ""
        f.response :json, content_type: /\bjson$/
        f.adapter Faraday.default_adapter
      end
    end

    def raw_connection
      @raw_connection ||= begin
        config.validate!

        Faraday.new(url: config.base_url) do |f|
          f.request :url_encoded
          f.request :authorization, :basic, config.api_key, ""
          f.adapter Faraday.default_adapter
        end
      end
    end

    def handle_response(response)
      case response.status
      when 200
        handle_success_response(response)
      when 401
        raise AuthenticationError.new("Invalid API key", response: response)
      when 404
        raise NotFoundError.new("Resource not found", response: response)
      when 429
        raise RateLimitError.new("Rate limit exceeded", response: response)
      when 500..599
        raise ServerError.new("Server error: #{response.status}", response: response)
      else
        raise Error.new("Unexpected response: #{response.status}", response: response)
      end
    end

    def handle_success_response(response)
      body = response.body

      return body unless body.is_a?(Hash)

      if body["success"] == false
        errors = body["errors"] || []
        message = body["message"] || errors.map { |e| e["message"] }.join(", ")
        raise ValidationError.new(message, errors: errors, response: response)
      end

      body
    end

    def handle_raw_response(response)
      case response.status
      when 200
        response.body
      when 401
        raise AuthenticationError.new("Invalid API key", response: response)
      when 404
        raise NotFoundError.new("Resource not found", response: response)
      when 429
        raise RateLimitError.new("Rate limit exceeded", response: response)
      when 500..599
        raise ServerError.new("Server error: #{response.status}", response: response)
      else
        raise Error.new("Unexpected response: #{response.status}", response: response)
      end
    end
  end
end
