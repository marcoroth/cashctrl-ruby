# frozen_string_literal: true

require "faraday"
require "json"

module CashCtrl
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

    MAX_REDIRECTS = 5

    def get(path, params = {})
      response = connection.get(path, prepare_params(params))
      handle_response(response)
    end

    def post(path, params = {})
      response = connection.post(path, prepare_params(params))
      handle_response(response)
    end

    def get_raw(path, params = {})
      response = raw_connection.get(path, prepare_params(params))
      response = follow_redirects(response)
      handle_raw_response(response)
    end

    def put_raw(url, body, content_type: "application/octet-stream")
      response = Faraday.put(url, body, "Content-Type" => content_type)
      return response if response.success?

      raise Error.new("Upload failed: #{response.status}", response: response)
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
      Resources::CashCtrlFile.new(self)
    end

    def file_categories
      Resources::CashCtrlFile::Category.new(self)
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

    def organization
      Resources::Organization.new(self)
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

    def prepare_params(params)
      params = params.transform_values { |value| encode_param(value) }
      params = params.merge(lang: config.language) if config.language
      params
    end

    def encode_param(value)
      case value
      when Array, Hash then value.to_json
      else value
      end
    end

    def follow_redirects(response)
      MAX_REDIRECTS.times do
        break unless [301, 302, 303, 307, 308].include?(response.status) && response.headers["location"]

        response = Faraday.get(response.headers["location"])
      end

      response
    end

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
      when 403
        raise PermissionError.new("API key lacks permission for this request", response: response)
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
        message = body["message"] || errors.map { |e| [e["field"], e["message"]].compact.join(": ") }.join(", ")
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
      when 403
        raise PermissionError.new("API key lacks permission for this request", response: response)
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
