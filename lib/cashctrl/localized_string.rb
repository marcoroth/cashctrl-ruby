# frozen_string_literal: true

require "rexml/document"

module CashCtrl
  class LocalizedString
    LOCALIZED_PATTERN = %r{<values>.*?</values>}m

    attr_reader :translations, :raw, :prefix

    def self.localized?(value)
      return false unless value.is_a?(String)

      value.match?(LOCALIZED_PATTERN)
    end

    def self.parse(value)
      return value unless localized?(value)

      new(value)
    end

    def initialize(xml_string)
      @translations = {}
      @raw = xml_string
      @prefix = ""

      parse_xml(xml_string)
    end

    def [](locale)
      value = @translations[locale.to_s.downcase]
      return nil unless value

      @prefix.empty? ? value : "#{@prefix}#{value}"
    end

    def to_s
      current_locale = if defined?(I18n) && I18n.respond_to?(:locale)
                         I18n.locale.to_s.downcase
                       else
                         CashCtrl.configuration&.language&.downcase || "en"
                       end

      value = @translations[current_locale] || @translations["en"] || @translations.values.first
      return @raw unless value

      @prefix.empty? ? value : "#{@prefix}#{value}"
    end

    def to_h
      @translations.dup
    end

    def inspect
      if @prefix.empty?
        "#<#{self.class.name} #{@translations.inspect}>"
      else
        "#<#{self.class.name} prefix=#{@prefix.inspect} #{@translations.inspect}>"
      end
    end

    def ==(other)
      case other
      when LocalizedString
        @translations == other.translations
      when String
        to_s == other
      else
        false
      end
    end

    alias eql? ==

    def hash
      @translations.hash
    end

    def method_missing(method_name, *args)
      locale = method_name.to_s.downcase

      if @translations.key?(locale)
        value = @translations[locale]
        @prefix.empty? ? value : "#{@prefix}#{value}"
      else
        super
      end
    end

    def respond_to_missing?(method_name, include_private = false)
      @translations.key?(method_name.to_s.downcase) || super
    end

    private

    def parse_xml(xml_string)
      match = xml_string.match(LOCALIZED_PATTERN)

      return unless match

      @prefix = xml_string[0...match.begin(0)]
      values_xml = match[0]

      doc = REXML::Document.new(values_xml)

      doc.root&.elements&.each do |element|
        locale = element.name.downcase
        @translations[locale] = element.text || ""
      end
    rescue REXML::ParseException
      @translations["raw"] = xml_string
    end
  end
end
