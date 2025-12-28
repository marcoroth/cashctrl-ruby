# frozen_string_literal: true

module Cashctrl
  module MCP
    class ToolGenerator
      RESOURCES = {
        "account" => { class: Resources::Account, name: "Account" },
        "account_category" => { class: Resources::Account::Category, name: "Account Category" },
        "account_bank" => { class: Resources::Account::Bank, name: "Bank Account" },
        "account_cost_center" => { class: Resources::Account::CostCenter, name: "Cost Center" },
        "person" => { class: Resources::Person, name: "Person/Contact" },
        "person_category" => { class: Resources::Person::Category, name: "Person Category" },
        "person_title" => { class: Resources::Person::Title, name: "Person Title" },
        "order" => { class: Resources::Order, name: "Order" },
        "order_category" => { class: Resources::Order::Category, name: "Order Category" },
        "journal" => { class: Resources::Journal, name: "Journal Entry" },
        "currency" => { class: Resources::Currency, name: "Currency" },
        "tax" => { class: Resources::Tax, name: "Tax Rate" },
        "fiscal_period" => { class: Resources::FiscalPeriod, name: "Fiscal Period" },
        "location" => { class: Resources::Location, name: "Location" },
        "rounding" => { class: Resources::Rounding, name: "Rounding" },
        "sequence_number" => { class: Resources::SequenceNumber, name: "Sequence Number" },
        "custom_field" => { class: Resources::CustomField, name: "Custom Field" },
        "text" => { class: Resources::Text, name: "Text Template" },
        "inventory_article" => { class: Resources::Inventory::Article, name: "Inventory Article" },
        "inventory_asset" => { class: Resources::Inventory::Asset, name: "Inventory Asset" },
        "inventory_unit" => { class: Resources::Inventory::Unit, name: "Inventory Unit" },
        "file" => { class: Resources::CashctrlFile, name: "File" },
      }.freeze

      SPECIAL_METHODS = {
        "account" => [
          { method: :balance, desc: "Get account balance", params: { id: { type: "integer", desc: "Account ID", required: true }, date: { type: "string", desc: "Date (YYYY-MM-DD)", required: false } } },
          { method: :find_by_number, desc: "Find account by number", positional: [:number], params: { number: { type: "string", desc: "Account number", required: true } } },
          { method: :categorize, desc: "Move accounts to category", params: { ids: { type: "string", desc: "Comma-separated account IDs", required: true }, target: { type: "integer", desc: "Target category ID", required: true } } },
        ],
        "account_cost_center" => [
          { method: :balance, desc: "Get cost center balance", params: { id: { type: "integer", desc: "Cost center ID", required: true }, date: { type: "string", desc: "Date (YYYY-MM-DD)", required: false } } },
        ],
        "account_category" => [
          { method: :tree, desc: "Get account category tree", params: {} },
        ],
        "currency" => [
          { method: :exchange_rate, desc: "Get exchange rate between currencies", params: { from: { type: "string", desc: "Source currency code (e.g., CHF)", required: true }, to: { type: "string", desc: "Target currency code (e.g., EUR)", required: true }, date: { type: "string", desc: "Date (YYYY-MM-DD)", required: false } } },
        ],
        "person" => [
          { method: :categorize, desc: "Move persons to category", params: { ids: { type: "string", desc: "Comma-separated person IDs", required: true }, target: { type: "integer", desc: "Target category ID", required: true } } },
        ],
        "person_category" => [
          { method: :tree, desc: "Get person category tree", params: {} },
        ],
        "order" => [
          { method: :update_status, desc: "Update order status", params: { id: { type: "integer", desc: "Order ID", required: true }, status: { type: "string", desc: "Status (D=Draft, S=Sent, P=Paid)", required: true } } },
          { method: :continue, desc: "Continue recurring order", params: { id: { type: "integer", desc: "Order ID", required: true } } },
          { method: :dossier, desc: "Get order dossier", params: { id: { type: "integer", desc: "Order ID", required: true } } },
        ],
        "order_category" => [
          { method: :tree, desc: "Get order category tree", params: {} },
        ],
        "fiscal_period" => [
          { method: :current, desc: "Get current fiscal period", params: {} },
          { method: :result, desc: "Get fiscal period result (profit/loss)", params: { id: { type: "integer", desc: "Fiscal period ID", required: true } } },
          { method: :switch, desc: "Switch to fiscal period", params: { id: { type: "integer", desc: "Fiscal period ID", required: true } } },
          { method: :complete, desc: "Complete fiscal period", params: { id: { type: "integer", desc: "Fiscal period ID", required: true } } },
          { method: :reopen, desc: "Reopen fiscal period", params: { id: { type: "integer", desc: "Fiscal period ID", required: true } } },
          { method: :depreciations, desc: "Get depreciations for fiscal period", params: { id: { type: "integer", desc: "Fiscal period ID", required: true } } },
          { method: :book_depreciations, desc: "Book depreciations for fiscal period", params: { id: { type: "integer", desc: "Fiscal period ID", required: true } } },
        ],
        "custom_field" => [
          { method: :types, desc: "Get available custom field types", params: {} },
          { method: :reorder, desc: "Reorder custom fields", params: { ids: { type: "string", desc: "Comma-separated field IDs in new order", required: true } } },
        ],
        "report" => [
          { method: :tree, desc: "Get report tree", params: {} },
        ],
        "setting" => [
          { method: :get, desc: "Get a specific setting value", params: { name: { type: "string", desc: "Setting name", required: true } } },
        ],
        "file" => [
          { method: :get, desc: "Download file content", params: { id: { type: "integer", desc: "File ID", required: true } } },
          { method: :prepare, desc: "Prepare file for upload", params: { mime_type: { type: "string", desc: "MIME type", required: true }, name: { type: "string", desc: "File name", required: true } } },
          { method: :persist, desc: "Persist uploaded files", params: { ids: { type: "string", desc: "Comma-separated file IDs", required: true } } },
        ],
      }.freeze

      class << self
        def generate_all
          tools = {}

          RESOURCES.each do |key, config|
            resource_class = config[:class]
            name = config[:name]

            tools.merge!(generate_crud_tools(key, resource_class, name))
            tools.merge!(generate_special_tools(key, resource_class, name))
          end

          tools
        end

        private

        def generate_special_tools(key, resource_class, name)
          tools = {}
          methods = SPECIAL_METHODS[key] || []

          methods.each do |method_config|
            tool_name = "#{key}_#{method_config[:method]}"
            tools[tool_name] = create_special_tool(tool_name, resource_class, name, method_config)
          end

          tools
        end

        def create_special_tool(tool_name, resource_class, name, method_config)
          method_sym = method_config[:method]
          desc = method_config[:desc]
          param_defs = method_config[:params]
          positional_args = method_config[:positional] || []

          klass = Class.new(RubyLLM::Tool) do
            define_singleton_method(:description) { "#{desc} (#{name})" }

            define_singleton_method(:parameters) do
              param_defs.transform_values do |p|
                Parameter.new(type: p[:type], description: p[:desc], required: p[:required])
              end
            end

            define_method(:resource_class) { resource_class }
            define_method(:method_sym) { method_sym }
            define_method(:positional_args) { positional_args }

            def execute(**args)
              args = args.transform_keys(&:to_sym)
              args[:id] = args[:id].to_i if args[:id]
              args[:target] = args[:target].to_i if args[:target]

              if positional_args.any?
                pos_values = positional_args.map { |key| args.delete(key) }
                result = resource_class.send(method_sym, *pos_values, **args)
              else
                result = resource_class.send(method_sym, **args)
              end

              case result
              when BigDecimal
                result.to_s("F")
              when Cashctrl::Resource
                result.raw_data
              when Cashctrl::Collection
                result.map(&:raw_data)
              else
                result
              end
            rescue Cashctrl::Error => e
              { error: e.message }
            end
          end

          klass.define_singleton_method(:tool_name) { tool_name }
          klass
        end

        def generate_crud_tools(key, resource_class, name)
          tools = {}

          tools["#{key}_list"] = create_list_tool(key, resource_class, name)
          tools["#{key}_read"] = create_read_tool(key, resource_class, name) unless not_implemented?(resource_class, :read)
          tools["#{key}_create"] = create_create_tool(key, resource_class, name) unless not_implemented?(resource_class, :create)
          tools["#{key}_update"] = create_update_tool(key, resource_class, name) unless not_implemented?(resource_class, :update)
          tools["#{key}_delete"] = create_delete_tool(key, resource_class, name) unless not_implemented?(resource_class, :delete)

          tools
        end

        def not_implemented?(resource_class, method)
          resource_class.method(method).source_location&.first&.include?("not_implemented") ||
            begin
              resource_class.send(method, id: 0)
              false
            rescue NotImplementedError
              true
            rescue StandardError
              false
            end
        end

        def create_list_tool(key, resource_class, name)
          klass = Class.new(RubyLLM::Tool) do
            define_singleton_method(:description) { "List #{name} records from CashCtrl (default limit: 25)" }

            define_singleton_method(:parameters) do
              {
                limit: Parameter.new(type: "integer", description: "Maximum number of records to return (default: 25)", required: false),
                fields: Parameter.new(type: "string", description: "Comma-separated list of fields to return (default: id,name,number or similar key fields)", required: false),
                filter: Parameter.new(type: "string", description: "JSON object with filter params (e.g., {\"accountId\":1} for journals)", required: false),
              }
            end

            define_method(:resource_class) { resource_class }

            def execute(limit: 25, fields: nil, filter: nil)
              filter_params = filter ? JSON.parse(filter, symbolize_names: true) : {}
              records = resource_class.list(**filter_params)
              records = records.take(limit.to_i) if limit

              if fields
                field_list = fields.split(",").map(&:strip).map(&:to_sym)
                records.map { |r| field_list.each_with_object({}) { |f, h| h[f] = r.raw_data[f.to_s] || r.raw_data[camelize(f)] } }
              else
                records.map { |r| summarize(r.raw_data) }
              end
            rescue JSON::ParserError => e
              { error: "Invalid filter JSON: #{e.message}" }
            rescue Cashctrl::Error => e
              { error: e.message }
            end

            private

            def summarize(data)
              keys = ["id", "number", "name", "firstName", "lastName", "code", "title", "nr", "total", "amount"]
              data.slice(*keys)
            end

            def camelize(sym)
              sym.to_s.gsub(/_([a-z])/) { ::Regexp.last_match(1).upcase }
            end
          end

          klass.define_singleton_method(:tool_name) { "#{key}_list" }
          klass
        end

        def create_read_tool(key, resource_class, name)
          klass = Class.new(RubyLLM::Tool) do
            define_singleton_method(:description) { "Read a single #{name} record by ID from CashCtrl" }

            define_singleton_method(:parameters) do
              {
                id: Parameter.new(type: "integer", description: "The ID of the #{name} to read", required: true),
              }
            end

            define_method(:resource_class) { resource_class }

            def execute(id:)
              record = resource_class.find(id)
              record.raw_data
            rescue Cashctrl::Error => e
              { error: e.message }
            end
          end

          klass.define_singleton_method(:tool_name) { "#{key}_read" }
          klass
        end

        def create_create_tool(key, resource_class, name)
          klass = Class.new(RubyLLM::Tool) do
            define_singleton_method(:description) { "Create a new #{name} record in CashCtrl" }

            define_singleton_method(:parameters) do
              {
                data: Parameter.new(
                  type: "string",
                  description: "JSON string with the #{name} data to create (see CashCtrl API docs for fields)",
                  required: true
                ),
              }
            end

            define_method(:resource_class) { resource_class }

            def execute(data:)
              params = JSON.parse(data, symbolize_names: true)
              result = resource_class.create(**params)
              result.is_a?(Hash) ? result : result.raw_data
            rescue JSON::ParserError => e
              { error: "Invalid JSON: #{e.message}" }
            rescue Cashctrl::Error => e
              { error: e.message }
            end
          end

          klass.define_singleton_method(:tool_name) { "#{key}_create" }
          klass
        end

        def create_update_tool(key, resource_class, name)
          klass = Class.new(RubyLLM::Tool) do
            define_singleton_method(:description) { "Update an existing #{name} record in CashCtrl" }

            define_singleton_method(:parameters) do
              {
                id: Parameter.new(type: "integer", description: "The ID of the #{name} to update", required: true),
                data: Parameter.new(
                  type: "string",
                  description: "JSON string with the #{name} fields to update",
                  required: true
                ),
              }
            end

            define_method(:resource_class) { resource_class }

            def execute(id:, data:)
              params = JSON.parse(data, symbolize_names: true)
              result = resource_class.update(id: id, **params)
              result.is_a?(Hash) ? result : result.raw_data
            rescue JSON::ParserError => e
              { error: "Invalid JSON: #{e.message}" }
            rescue Cashctrl::Error => e
              { error: e.message }
            end
          end

          klass.define_singleton_method(:tool_name) { "#{key}_update" }
          klass
        end

        def create_delete_tool(key, resource_class, name)
          klass = Class.new(RubyLLM::Tool) do
            define_singleton_method(:description) { "Delete #{name} record(s) from CashCtrl" }

            define_singleton_method(:parameters) do
              {
                ids: Parameter.new(
                  type: "string",
                  description: "Comma-separated list of #{name} IDs to delete",
                  required: true
                ),
              }
            end

            define_method(:resource_class) { resource_class }

            def execute(ids:)
              id_array = ids.split(",").map { |id| id.strip.to_i }
              resource_class.delete(ids: id_array)
            rescue Cashctrl::Error => e
              { error: e.message }
            end
          end

          klass.define_singleton_method(:tool_name) { "#{key}_delete" }
          klass
        end
      end

      Parameter = Struct.new(:type, :description, :required, keyword_init: true)
    end
  end
end
