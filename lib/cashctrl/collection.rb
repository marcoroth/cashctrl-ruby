# frozen_string_literal: true

module CashCtrl
  class Collection
    include Enumerable

    attr_reader :data, :total, :summary, :properties, :resource_class

    def self.from_response(response, resource_class: Resource, resource: nil)
      data = response.is_a?(Array) ? response : (response["data"] || [])

      new(
        data: data,
        total: response.is_a?(Hash) ? response["total"] : nil,
        summary: response.is_a?(Hash) ? response["summary"] : nil,
        properties: response.is_a?(Hash) ? response["properties"] : nil,
        resource_class: resource_class,
        resource: resource
      )
    end

    def initialize(data:, total: nil, summary: nil, properties: nil, resource_class: Resource, resource: nil)
      @resource_class = resource_class
      @data = data.map { |item| resource_class.from_response(item, resource: resource) }
      @total = total || @data.size
      @summary = summary
      @properties = properties
    end

    def each(&)
      @data.each(&)
    end

    def size
      @data.size
    end

    alias length size
    alias count size

    def empty?
      @data.empty?
    end

    def first
      @data.first
    end

    def last
      @data.last
    end

    def [](index)
      @data[index]
    end

    def to_a
      @data.dup
    end

    def to_h
      {
        "data" => @data.map(&:to_h),
        "total" => @total,
        "summary" => @summary,
        "properties" => @properties,
      }
    end

    def to_json(*)
      to_h.to_json(*)
    end

    def inspect
      "#<#{self.class.name} total=#{@total} size=#{size} resource_class=#{@resource_class.name}>"
    end
  end
end
