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

      def self.list_params(*names)
        @list_params = own_list_params + names.map { |name| camelize_key(name).to_sym } if names.any?
        inherited = superclass.respond_to?(:list_params) ? superclass.list_params : []
        inherited + own_list_params
      end

      def self.own_list_params
        @list_params || []
      end

      def self.camelize_key(key)
        key.to_s.gsub(/_([a-z])/) { Regexp.last_match(1).upcase }
      end

      list_params :query, :category_id, :fiscal_period_id, :only_active, :columns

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

      def all
        Relation.new(self)
      end

      [
        :where, :order, :limit, :offset, :first, :last, :count, :exists?, :pluck,
        :find_by, :find_by!, :find_each, :in_batches, :find_in_batches, :delete_all, :destroy_all, :includes
      ].each do |method_name|
        define_method(method_name) do |*args, **kwargs, &block|
          all.public_send(method_name, *args, **kwargs, &block)
        end
      end

      def pageable?
        method(:list).owner == Base
      end

      def list_param?(key)
        self.class.list_params.include?(self.class.camelize_key(key).to_sym)
      end

      def read(id:)
        response = client.get("#{api_path}/read.json", id: id)
        raise NotFoundError, "#{self.class.name} #{id} not found" unless response.is_a?(Hash) && response["data"]

        model_class.from_response(response, resource: self)
      rescue ValidationError => e
        raise unless e.errors.empty?

        raise NotFoundError.new(e.message, response: e.response)
      end

      def find(*ids)
        many = ids.first.is_a?(Array) || ids.size > 1
        ids = ids.flatten
        raise ArgumentError, "find needs at least one id" if ids.empty?

        many ? ids.map { |id| read(id: id) } : read(id: ids.first)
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

      def update(id, **changes)
        record = find(id)
        record.reload if record.update(normalize_attributes(changes))
        record
      end

      def update!(id, **changes)
        record = find(id)
        record.update!(normalize_attributes(changes))
        record.reload
      end

      def replace(id, **attributes)
        response = client.post("#{api_path}/update.json", camelize_keys({ id: id, **attributes }))
        wrap_response(response)
      end

      def delete(*ids)
        client.post("#{api_path}/delete.json", ids: csv(ids.flatten))
      end

      def destroy(*ids)
        records = find(*ids)
        Array(records).each(&:destroy)
        records
      end

      def save_record(record)
        if record.new_record?
          client.post("#{api_path}/create.json", record_attributes(record))
        else
          client.post("#{api_path}/update.json", { "id" => record.id, **record_attributes(record) })
        end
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
        associations = model_class.associations

        attributes.to_h do |key, value|
          association = associations[key.to_sym]
          next [key, value] unless association

          [association[:foreign_key], value.is_a?(Resource) ? value.id : value]
        end
      end

      def record_attributes(record)
        record.api_attributes
      end

      def api_params(**params)
        camelize_keys(params.compact)
      end

      def camelize_keys(params)
        params.transform_keys { |key| self.class.camelize_key(key) }
      end

      def csv(values)
        Array(values).join(",")
      end

      def tree_collection(response)
        Collection.from_response(response, resource_class: model_class, resource: self)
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
