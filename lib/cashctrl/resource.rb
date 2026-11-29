# frozen_string_literal: true

require "bigdecimal"
require "date"
require "json"

module CashCtrl
  class Resource
    class << self
      def attribute(name, type: :string, readonly: false)
        attributes[name.to_sym] = { type: type, readonly: readonly }

        define_method(name) do
          @attributes[name.to_sym]
        end

        return if readonly

        define_method("#{name}=") do |value|
          @attributes[name.to_sym] = value
        end
      end

      def attributes
        @attributes ||= {}
      end

      def inherited(subclass)
        super

        subclass.instance_variable_set(:@attributes, attributes.dup)
      end

      def from_response(response)
        return nil if response.nil?

        data = response.is_a?(Hash) && response.key?("data") ? response["data"] : response
        new(data)
      end
    end

    attribute :id, type: :integer, readonly: true
    attribute :created, type: :datetime, readonly: true
    attribute :created_by, type: :string, readonly: true
    attribute :last_updated, type: :datetime, readonly: true
    attribute :last_updated_by, type: :string, readonly: true

    attr_reader :raw_data

    def initialize(attributes = {})
      @raw_data = attributes.dup.freeze
      @attributes = {}
      @original_attributes = attributes.transform_keys { |k| underscore(k.to_s).to_sym }

      self.class.attributes.each do |name, meta|
        camel_key = camelize(name.to_s)
        snake_key = name.to_sym

        value = attributes[camel_key] || attributes[camel_key.to_sym] || attributes[snake_key.to_s] || attributes[snake_key]

        @attributes[snake_key] = coerce_value(value, meta[:type])
      end

      @extra_attributes = {}

      attributes.each do |key, value|
        snake_key = underscore(key.to_s).to_sym

        @extra_attributes[snake_key] = value unless self.class.attributes.key?(snake_key)
      end
    end

    def [](key)
      snake_key = underscore(key.to_s).to_sym
      @attributes[snake_key] || @extra_attributes[snake_key]
    end

    def []=(key, value)
      snake_key = underscore(key.to_s).to_sym
      if self.class.attributes.key?(snake_key)
        @attributes[snake_key] = value
      else
        @extra_attributes[snake_key] = value
      end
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

    def persisted?
      !id.nil?
    end

    def ==(other)
      other.is_a?(self.class) && id == other.id
    end

    alias eql? ==

    def hash
      [self.class, id].hash
    end

    def method_missing(method_name, *args)
      snake_key = method_name.to_s.delete_suffix("=").to_sym

      if method_name.to_s.end_with?("=")
        @extra_attributes[snake_key] = args.first
      elsif @extra_attributes.key?(snake_key)
        coerce_dynamic_value(@extra_attributes[snake_key])
      elsif @original_attributes.key?(snake_key)
        coerce_dynamic_value(@original_attributes[snake_key])
      end
    end

    def respond_to_missing?(method_name, include_private = false)
      snake_key = method_name.to_s.delete_suffix("=").to_sym
      @extra_attributes.key?(snake_key) || @original_attributes.key?(snake_key) || super
    end

    private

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
