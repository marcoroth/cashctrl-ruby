# frozen_string_literal: true

module CashCtrl
  module Resources
    class Base
      PAGE_SIZE = 100

      def self.api_path(path = nil)
        if path
          @api_path = path
        else
          @api_path
        end
      end

      def self.model_class(klass = nil)
        if klass
          @model_class = klass
        else
          @model_class || Resource
        end
      end

      def self.client
        CashCtrl.client
      end

      def self.with_client(client)
        resource = allocate
        resource.send(:initialize, client)
        resource
      end

      def self.new(attributes = {}, **)
        with_client(client).build(attributes, **)
      end

      def self.method_missing(name, ...)
        return super unless public_method_defined?(name)

        with_client(client).public_send(name, ...)
      end

      def self.respond_to_missing?(name, include_private = false)
        public_method_defined?(name) || super
      end

      attr_reader :client

      def initialize(client)
        @client = client
      end

      def api_path
        self.class.api_path
      end

      def model_class
        self.class.model_class
      end

      def build(attributes = {}, **kwargs)
        model_class.new(camelize_keys(normalize_attributes(attributes.merge(kwargs))), resource: self)
      end

      def list(**params)
        response = client.get("#{api_path}/list.json", api_params(**params))
        Collection.from_response(response, resource_class: model_class, resource: self)
      end

      def all(**params)
        return list(**params) unless method(:list).owner == Base

        page_size = params.fetch(:limit, PAGE_SIZE)
        start = params.fetch(:start, 0)
        data = []
        response = nil

        loop do
          response = client.get("#{api_path}/list.json", api_params(**params, start: start, limit: page_size))
          page = response["data"] || []
          data.concat(page)
          start += page.size

          break if page.size < page_size || data.size >= response["total"].to_i
        end

        Collection.from_response(
          response.merge("data" => data, "total" => data.size), resource_class: model_class, resource: self
        )
      end

      def read(id:)
        response = client.get("#{api_path}/read.json", id: id)
        model_class.from_response(response, resource: self)
      end

      def find(id)
        read(id: id)
      end

      def create(...)
        record = build(...)
        record.save ? read_back(record) : record
      end

      def create!(...)
        record = build(...)
        record.save!
        read_back(record)
      end

      def update(id:, **changes)
        record = find(id)
        record.reload if record.update(normalize_attributes(changes))
        record
      end

      def update!(id:, **changes)
        record = find(id)
        record.update!(normalize_attributes(changes))
        record.reload
      end

      def replace(id:, **attributes)
        response = client.post("#{api_path}/update.json", camelize_keys({ id: id, **attributes }))
        wrap_response(response)
      end

      def delete(ids:)
        ids_param = Array(ids).join(",")
        client.post("#{api_path}/delete.json", ids: ids_param)
      end

      def save_record(record)
        if record.new_record?
          client.post("#{api_path}/create.json", record_attributes(record))
        else
          client.post("#{api_path}/update.json", { "id" => record.id, **record_attributes(record) })
        end
      end

      def first
        list.first
      end

      def last
        list.last
      end

      def list_csv(**params)
        client.get_raw("#{api_path}/list.csv", api_params(**params))
      end

      def list_xlsx(**params)
        client.get_raw("#{api_path}/list.xlsx", api_params(**params))
      end

      def list_pdf(**params)
        client.get_raw("#{api_path}/list.pdf", api_params(**params))
      end

      private

      def normalize_attributes(attributes)
        attributes
      end

      def record_attributes(record)
        record.api_attributes
      end

      def api_params(**params)
        camelize_keys(params.compact)
      end

      def camelize_keys(params)
        params.transform_keys { |key| key.to_s.gsub(/_([a-z])/) { Regexp.last_match(1).upcase } }
      end

      def csv(values)
        Array(values).join(",")
      end

      def read_back(record)
        return record if record.new_record?

        record.reload
      rescue NotImplementedError
        record.response
      end

      def wrap_response(response)
        return response unless response.is_a?(Hash) && response["data"]

        if response["data"].is_a?(Array)
          Collection.from_response(response, resource_class: model_class, resource: self)
        else
          model_class.from_response(response["data"], resource: self)
        end
      end
    end
  end
end
