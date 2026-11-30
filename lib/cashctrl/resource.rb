# frozen_string_literal: true

require "bigdecimal"
require "date"
require "json"

module CashCtrl
  class Resource
    def self.attribute(name, type: :string, readonly: false)
      attributes[name.to_sym] = { type: type, readonly: readonly }

      define_method(name) do
        @attributes[name.to_sym]
      end

      return if readonly

      define_method("#{name}=") do |value|
        write_attribute(name, value)
      end
    end

    def self.attributes
      @attributes ||= {}
    end

    def self.belongs_to(name, resource:, foreign_key: :"#{name}_id")
      associations[name.to_sym] = { resource: resource, foreign_key: foreign_key.to_sym }

      define_method(name) do
        read_association(name.to_sym)
      end

      define_method("#{name}=") do |record|
        write_association(name.to_sym, record)
      end
    end

    def self.associations
      @associations ||= {}
    end

    def self.has_many(name, resource:, foreign_key:)
      define_method(name) do
        Resources.const_get(resource).with_client(association_client).where(foreign_key => id)
      end
    end

    def self.nested(name, model:)
      define_method(name) do
        read_nested(name.to_sym, model)
      end
    end

    def self.inherited(subclass)
      super

      subclass.instance_variable_set(:@attributes, attributes.dup)
      subclass.instance_variable_set(:@associations, associations.dup)
    end

    def self.from_response(response, resource: nil)
      return nil if response.nil?

      data = response.is_a?(Hash) && response.key?("data") ? response["data"] : response
      new(data, resource: resource)
    end

    attribute :id, type: :integer, readonly: true
    attribute :created, type: :datetime, readonly: true
    attribute :created_by, type: :string, readonly: true
    attribute :last_updated, type: :datetime, readonly: true
    attribute :last_updated_by, type: :string, readonly: true

    attr_reader :raw_data, :response
    attr_accessor :resource

    def initialize(attributes = {}, resource: nil, client: nil)
      @resource = resource
      @client = client
      @destroyed = false
      @saved_changes = {}
      load_attributes(attributes)
    end

    def [](key)
      snake_key = underscore(key.to_s).to_sym
      @attributes.key?(snake_key) ? @attributes[snake_key] : @extra_attributes[snake_key]
    end

    def []=(key, value)
      write_attribute(key, value)
    end

    def attributes
      @attributes.merge(@extra_attributes).transform_keys(&:to_s)
    end

    def assign_attributes(new_attributes)
      new_attributes.each do |key, value|
        if self.class.associations.key?(key.to_sym)
          write_association(key.to_sym, value)
        else
          write_attribute(key, value)
        end
      end
    end

    alias attributes= assign_attributes

    def changed?
      @changes.any?
    end

    def changed
      @changes.keys.map(&:to_s)
    end

    def changes
      @changes.transform_keys(&:to_s)
    end

    def saved_changes
      @saved_changes.transform_keys(&:to_s)
    end

    def attribute_changed?(name)
      @changes.key?(underscore(name.to_s).to_sym)
    end

    def attribute_was(name)
      snake_key = underscore(name.to_s).to_sym
      @changes.key?(snake_key) ? @changes[snake_key].first : self[snake_key]
    end

    def errors
      @errors ||= Errors.new
    end

    def association(name)
      options = self.class.associations.fetch(name.to_sym) { raise ArgumentError, "Unknown association: #{name}" }
      Resources.const_get(options[:resource]).with_client(association_client)
    end

    def preload_association(name, record)
      @association_cache[name.to_sym] = [self[self.class.associations[name.to_sym][:foreign_key]].to_i, record]
    end

    def association_client
      @client || resource&.client || CashCtrl.client
    end

    def children
      @children ||= Array(@extra_attributes[:children]).map { |child| self.class.new(child, resource: resource) }
    end

    def new_record?
      id.nil?
    end

    def persisted?
      !new_record? && !destroyed?
    end

    def destroyed?
      @destroyed
    end

    def save
      save!
    rescue ValidationError
      false
    end

    def save!
      errors.clear
      response = bound_resource.save_record(self)
      @attributes[:id] = response["insertId"].to_i if new_record? && response["insertId"]
      @response = response
      changes_applied
      true
    rescue ValidationError => e
      errors.add_api_errors(e)
      e.record = self
      raise
    end

    def update(new_attributes = {}, **kwargs)
      assign_attributes(new_attributes.merge(kwargs))
      save
    end

    def update!(new_attributes = {}, **kwargs)
      assign_attributes(new_attributes.merge(kwargs))
      save!
    end

    def destroy
      errors.clear
      @response = bound_resource.delete(id)
      @destroyed = true
      self
    rescue ValidationError => e
      errors.add_api_errors(e)
      false
    end

    def reload
      fresh = bound_resource.read(id: id)
      load_attributes(fresh.raw_data)
      errors.clear
      self
    end

    def attach(*files)
      raise Error, "#{bound_resource.class.name} does not support attachments" unless bound_resource.respond_to?(:attach)

      @response = bound_resource.attach(id, *files)
      reload
    end

    def api_attributes
      writable = self.class.attributes.reject { |_name, meta| meta[:readonly] }.keys
      values = @attributes.slice(*writable).merge(@extra_attributes.slice(*@changes.keys))

      values
        .reject { |name, value| value.nil? && !@changes.key?(name) }
        .to_h { |name, value| [camelize(name.to_s), serialize_value(value)] }
    end

    def to_h
      result = {}

      @attributes.each do |key, value|
        result[camelize(key.to_s)] = value
      end

      @extra_attributes.each do |key, value|
        result[camelize(key.to_s)] = value
      end

      result
    end

    def to_json(*)
      to_h.to_json(*)
    end

    def inspect
      attrs = @attributes.map { |key, value| "#{key}: #{value.inspect}" }.join(", ")

      "#<#{self.class.name} #{attrs}>"
    end

    def ==(other)
      return true if equal?(other)

      other.is_a?(self.class) && !id.nil? && id == other.id
    end

    alias eql? ==

    def hash
      [self.class, id].hash
    end

    def method_missing(method_name, *args)
      name = method_name.to_s
      snake_key = name.delete_suffix("=").to_sym

      if name.end_with?("_changed?") && attribute?(name.delete_suffix("_changed?"))
        attribute_changed?(name.delete_suffix("_changed?"))
      elsif name.end_with?("_was") && attribute?(name.delete_suffix("_was"))
        attribute_was(name.delete_suffix("_was"))
      elsif name.end_with?("=")
        write_attribute(snake_key, args.first)
      elsif @extra_attributes.key?(snake_key)
        coerce_dynamic_value(@extra_attributes[snake_key])
      elsif @original_attributes.key?(snake_key)
        coerce_dynamic_value(@original_attributes[snake_key])
      end
    end

    def respond_to_missing?(method_name, include_private = false)
      name = method_name.to_s.delete_suffix("=").delete_suffix("_changed?").delete_suffix("_was")
      attribute?(name) || super
    end

    private

    def load_attributes(attributes)
      @children = nil
      @association_cache = {}
      @nested_cache = {}
      @raw_data = attributes.dup.freeze
      @attributes = {}
      @changes = {}
      @original_attributes = attributes.transform_keys { |k| underscore(k.to_s).to_sym }

      self.class.attributes.each do |name, meta|
        @attributes[name] = coerce_value(@original_attributes[name], meta[:type])
      end

      @extra_attributes = @original_attributes.reject { |key, _value| self.class.attributes.key?(key) }
    end

    def write_attribute(key, value)
      snake_key = underscore(key.to_s).to_sym
      meta = self.class.attributes[snake_key]
      value = coerce_value(value, meta[:type]) if meta
      original = @changes.key?(snake_key) ? @changes[snake_key].first : self[snake_key]

      if original == value
        @changes.delete(snake_key)
      else
        @changes[snake_key] = [original, value]
      end

      if meta
        @attributes[snake_key] = value
      else
        @extra_attributes[snake_key] = value
      end
    end

    def read_association(name)
      id = self[self.class.associations[name][:foreign_key]].to_i
      return nil if id.zero?

      cached = @association_cache[name]
      return cached.last if cached && cached.first == id

      record = begin
        association(name).find(id)
      rescue NotFoundError
        nil
      end

      @association_cache[name] = [id, record]
      record
    end

    def write_association(name, record)
      write_attribute(self.class.associations[name][:foreign_key], record.is_a?(Resource) ? record.id : record)
      @association_cache[name] = [record.id, record] if record.is_a?(Resource)
    end

    def read_nested(name, model)
      raw = self[name]
      raw = JSON.parse(raw) if raw.is_a?(String)
      cached = @nested_cache[name]
      return cached.last if cached && cached.first.equal?(raw)

      records = Array(raw).map do |item|
        item.is_a?(Resource) ? item : Models.const_get(model).new(item, client: association_client)
      end
      @nested_cache[name] = [raw, records]
      records
    end

    def attribute?(name)
      snake_key = name.to_sym
      self.class.attributes.key?(snake_key) || @extra_attributes.key?(snake_key)
    end

    def changes_applied
      @saved_changes = @changes
      @changes = {}
    end

    def bound_resource
      @resource || raise(Error, "#{self.class.name} is not bound to a resource")
    end

    def serialize_value(value)
      case value
      when nil then ""
      when DateTime, Time then value.strftime("%Y-%m-%d %H:%M:%S")
      when Date then value.iso8601
      when BigDecimal then value.to_s("F")
      when LocalizedString then value.raw
      when Array then value.map { |item| item.is_a?(Resource) ? item.to_h : item }
      else value
      end
    end

    def coerce_dynamic_value(value)
      return value unless value.is_a?(String)

      LocalizedString.localized?(value) ? LocalizedString.parse(value) : value
    end

    def coerce_value(value, type)
      return nil if value.nil?

      case type
      when :integer
        value.to_i
      when :decimal, :float
        value.is_a?(BigDecimal) ? value : BigDecimal(value.to_s)
      when :boolean
        [true, "true", 1].include?(value)
      when :date
        value.is_a?(Date) ? value : Date.parse(value.to_s)
      when :datetime
        case value
        when DateTime then value
        when Time then value.to_datetime
        else DateTime.parse(value.to_s)
        end
      when :json
        value.is_a?(String) ? JSON.parse(value) : value
      when :localized
        LocalizedString.parse(value)
      when :string
        # Auto-detect localized strings
        LocalizedString.localized?(value) ? LocalizedString.parse(value) : value
      else
        value
      end
    rescue ArgumentError, JSON::ParserError
      value
    end

    def underscore(string)
      string.gsub(/([A-Z])/, '_\1').sub(/^_/, "").downcase
    end

    def camelize(string)
      string.split("_").each_with_index.map { |part, index| index.zero? ? part : part.capitalize }.join
    end
  end
end
