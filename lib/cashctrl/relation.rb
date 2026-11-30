# frozen_string_literal: true

module CashCtrl
  class Relation
    include Enumerable

    attr_reader :resource, :params, :filters, :sort_value, :dir_value, :limit_value, :offset_value

    def initialize(resource, params: {}, filters: [], sort: nil, dir: nil, limit: nil, offset: nil)
      @resource = resource
      @params = params
      @filters = filters
      @sort_value = sort
      @dir_value = dir
      @limit_value = limit
      @offset_value = offset
      @records = nil
    end

    def where(conditions = {}, **kwargs)
      conditions = resolve_associations(conditions.merge(kwargs))
      raw_filter = conditions.delete(:filter) || conditions.delete("filter")
      list_params, field_filters = conditions.partition { |key, _value| resource.list_param?(key) }.map(&:to_h)

      spawn(
        params: params.merge(list_params.transform_keys(&:to_sym)),
        filters: filters + filters_for(field_filters) + filters_for(raw_filter)
      )
    end

    def order(*fields, **directions)
      field, direction = fields.any? ? [fields.first, :asc] : directions.first
      raise ArgumentError, "order needs a field" unless field

      spawn(sort: camelize(field), dir: direction.to_s.upcase)
    end

    def limit(value)
      spawn(limit: value)
    end

    def offset(value)
      spawn(offset: value)
    end

    def to_a
      load
      @records.dup
    end

    alias to_ary to_a

    def each(&)
      return enum_for(:each) unless block_given?

      load
      @records.each(&)
    end

    def load
      @records ||= fetch_records
      self
    end

    def reload
      @records = nil
      load
    end

    def loaded?
      !@records.nil?
    end

    def first(count = nil)
      records = loaded? ? @records.first(count || 1) : limit(count || 1).to_a
      count ? records : records.first
    end

    def last(count = nil)
      count ? to_a.last(count) : to_a.last
    end

    def count
      return @records.size if loaded?

      total = resource.list(**request_params(start: offset_value || 0, limit: 1)).total.to_i
      total -= offset_value.to_i
      total = [total, limit_value].min if limit_value
      [total, 0].max
    end

    alias size count

    def empty?
      count.zero?
    end

    def exists?(conditions = nil)
      relation = case conditions
                 when nil then self
                 when Hash then where(conditions)
                 else where(id: conditions)
                 end

      !relation.empty?
    end

    def pluck(*attributes)
      map do |record|
        values = attributes.map { |attribute| record[attribute] }
        attributes.one? ? values.first : values
      end
    end

    def find(*ids, &block)
      return super(&block) if block

      resource.find(*ids)
    end

    def find_by(conditions = {}, **)
      where(conditions, **).first
    end

    def find_by!(conditions = {}, **kwargs)
      find_by(conditions, **kwargs) || raise(NotFoundError, "#{resource.class.name} not found for #{conditions.merge(kwargs)}")
    end

    def in_batches(of: Resources::Base::PAGE_SIZE)
      return enum_for(:in_batches, of: of) unless block_given?

      start = offset_value || 0
      remaining = limit_value

      loop do
        size = remaining ? [of, remaining].min : of
        break if size <= 0

        batch = resource.list(**request_params(start: start, limit: size))
        yield batch.to_a unless batch.empty?

        start += batch.size
        remaining -= batch.size if remaining
        break if batch.size < size || (batch.total && start >= batch.total.to_i)
      end
    end

    alias find_in_batches in_batches

    def find_each(batch_size: Resources::Base::PAGE_SIZE, &block)
      return enum_for(:find_each, batch_size: batch_size) unless block

      in_batches(of: batch_size) { |batch| batch.each(&block) }
    end

    def delete_all
      ids = pluck(:id)
      ids.empty? ? nil : resource.delete(ids)
    end

    def destroy_all
      to_a.each(&:destroy)
    end

    def request_params(start: nil, limit: nil)
      request = params.dup
      request[:filter] = filters if filters.any?
      request[:sort] = sort_value if sort_value
      request[:dir] = dir_value if dir_value
      request[:start] = start if start
      request[:limit] = limit if limit
      request
    end

    def inspect
      "#<#{self.class.name} #{resource.class.name} #{request_params.inspect}>"
    end

    private

    def spawn(**changes)
      self.class.new(
        resource,
        params: changes.fetch(:params, params),
        filters: changes.fetch(:filters, filters),
        sort: changes.fetch(:sort, sort_value),
        dir: changes.fetch(:dir, dir_value),
        limit: changes.fetch(:limit, limit_value),
        offset: changes.fetch(:offset, offset_value)
      )
    end

    def fetch_records
      return resource.list(**request_params).to_a unless resource.pageable?

      records = []
      in_batches { |batch| records.concat(batch) }
      records
    end

    def resolve_associations(conditions)
      associations = resource.model_class.associations

      conditions.to_h do |key, value|
        association = associations[key.to_sym]
        key = association[:foreign_key] if association
        [key, value.is_a?(Resource) ? value.id : value]
      end
    end

    def filters_for(conditions)
      case conditions
      when nil then []
      when Array then conditions
      else conditions.map { |field, value| { comparison: "eq", field: camelize(field), value: value } }
      end
    end

    def camelize(field)
      field.to_s.gsub(/_([a-z])/) { Regexp.last_match(1).upcase }
    end
  end
end
