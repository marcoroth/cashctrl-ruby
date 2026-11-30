# frozen_string_literal: true

require "bigdecimal"
require "date"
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

    RESOURCES = {
      accounts: "Account",
      account_banks: "Account::Bank",
      account_categories: "Account::Category",
      account_cost_centers: "Account::CostCenter",
      account_cost_center_categories: "Account::CostCenter::Category",
      currencies: "Currency",
      custom_fields: "CustomField",
      custom_field_groups: "CustomField::Group",
      files: "File",
      file_categories: "File::Category",
      fiscal_periods: "FiscalPeriod",
      fiscal_period_tasks: "FiscalPeriod::Task",
      history: "History",
      inventory_articles: "Inventory::Article",
      inventory_article_categories: "Inventory::Article::Category",
      inventory_article_imports: "Inventory::Article::Import",
      inventory_assets: "Inventory::Asset",
      inventory_asset_categories: "Inventory::Asset::Category",
      inventory_units: "Inventory::Unit",
      journals: "Journal",
      journal_imports: "Journal::Import",
      journal_import_entries: "Journal::Import::Entry",
      locations: "Location",
      orders: "Order",
      order_book_entries: "Order::BookEntry",
      order_categories: "Order::Category",
      order_documents: "Order::Document",
      order_layouts: "Order::Layout",
      order_payments: "Order::Payment",
      organization: "Organization",
      people: "Person",
      person_categories: "Person::Category",
      person_imports: "Person::Import",
      person_titles: "Person::Title",
      reports: "Report",
      report_collections: "Report::Collection",
      report_elements: "Report::Element",
      roundings: "Rounding",
      salary_book_entries: "Salary::BookEntry",
      salary_categories: "Salary::Category",
      salary_certificates: "Salary::Certificate",
      salary_certificate_documents: "Salary::Certificate::Document",
      salary_certificate_templates: "Salary::Certificate::Template",
      salary_documents: "Salary::Document",
      salary_fields: "Salary::Field",
      salary_insurance_types: "Salary::Insurance::Type",
      salary_layouts: "Salary::Layout",
      salary_payments: "Salary::Payment",
      salary_settings: "Salary::Setting",
      salary_statements: "Salary::Statement",
      salary_statuses: "Salary::Status",
      salary_sums: "Salary::Sum",
      salary_templates: "Salary::Template",
      salary_types: "Salary::Type",
      sequence_numbers: "SequenceNumber",
      settings: "Setting",
      taxes: "Tax",
      texts: "Text",
    }.freeze

    RESOURCES.each do |name, resource|
      define_method(name) do
        Resources.const_get(resource).with_client(self)
      end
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
      when BigDecimal then value.to_s("F")
      when DateTime, Time then value.strftime("%Y-%m-%d %H:%M:%S")
      when Date then value.iso8601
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
        message = body["message"] || body["errorMessage"] ||
                  errors.map { |e| [e["field"], e["message"]].compact.join(": ") }.join(", ")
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
