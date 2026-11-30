# frozen_string_literal: true

module CashCtrl
  class Errors
    include Enumerable

    def initialize
      @messages = {}
    end

    def add(attribute, message)
      (@messages[attribute.to_sym] ||= []) << message
    end

    def add_api_errors(error)
      error.errors.each do |entry|
        field = entry["field"].to_s.gsub(/([A-Z])/) { "_#{Regexp.last_match(1).downcase}" }
        add(field.empty? ? :base : field, entry["message"])
      end

      add(:base, error.message) if error.errors.empty? && error.message
    end

    def [](attribute)
      @messages.fetch(attribute.to_sym, [])
    end

    def messages
      @messages.transform_values(&:dup)
    end

    alias to_h messages

    def include?(attribute)
      @messages.key?(attribute.to_sym)
    end

    def each(&)
      @messages.each { |attribute, messages| messages.each { |message| yield attribute, message } }
    end

    def full_messages
      map { |attribute, message| full_message(attribute, message) }
    end

    def full_messages_for(attribute)
      self[attribute].map { |message| full_message(attribute.to_sym, message) }
    end

    def size
      @messages.values.sum(&:size)
    end

    alias count size

    def empty?
      @messages.empty?
    end

    def clear
      @messages.clear
    end

    def inspect
      "#<#{self.class.name} #{@messages.inspect}>"
    end

    private

    def full_message(attribute, message)
      return message if attribute == :base

      "#{attribute.to_s.tr("_", " ").capitalize} #{message}"
    end
  end
end
