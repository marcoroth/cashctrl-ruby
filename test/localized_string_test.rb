# frozen_string_literal: true

require "test_helper"

class LocalizedStringTest < Minitest::Spec
  describe "LocalizedString" do
    it "detects localized strings" do
      localized = "<values><de>Deutsch</de><en>English</en></values>"
      plain = "Just a plain string"

      assert Cashctrl::LocalizedString.localized?(localized)
      refute Cashctrl::LocalizedString.localized?(plain)
      refute Cashctrl::LocalizedString.localized?(nil)
      refute Cashctrl::LocalizedString.localized?(123)
    end

    it "parses localized XML strings" do
      xml = "<values><de>Deutsch</de><en>English</en><fr>Français</fr></values>"
      localized = Cashctrl::LocalizedString.new(xml)

      assert_equal "Deutsch", localized.de
      assert_equal "English", localized.en
      assert_equal "Français", localized.fr
      assert_equal({ "de" => "Deutsch", "en" => "English", "fr" => "Français" }, localized.to_h)
    end

    it "accesses translations via bracket notation" do
      xml = "<values><de>Deutsch</de><en>English</en></values>"
      localized = Cashctrl::LocalizedString.new(xml)

      assert_equal "Deutsch", localized["de"]
      assert_equal "English", localized["en"]
      assert_equal "Deutsch", localized[:de]
      assert_nil localized["it"]
    end

    it "handles prefixed localized strings" do
      xml = "CHF <values><de>Schweizer Franken</de><en>Swiss Franc</en></values>"
      localized = Cashctrl::LocalizedString.new(xml)

      assert_equal "CHF ", localized.prefix
      assert_equal "CHF Schweizer Franken", localized.de
      assert_equal "CHF Swiss Franc", localized.en
      assert_equal "CHF Swiss Franc", localized["en"]
    end

    it "returns empty hash for non-matching strings" do
      invalid = "Not valid <xml"
      localized = Cashctrl::LocalizedString.new(invalid)

      assert_equal({}, localized.to_h)
    end

    it "returns raw string for invalid localized XML" do
      invalid = "<values><de>Broken</values>"
      localized = Cashctrl::LocalizedString.new(invalid)

      assert_equal({ "raw" => invalid }, localized.to_h)
    end

    it "returns to_s based on current locale" do
      xml = "<values><de>Deutsch</de><en>English</en></values>"
      localized = Cashctrl::LocalizedString.new(xml)

      # Default falls back to "en" or first available
      assert_includes ["Deutsch", "English"], localized.to_s
    end

    it "compares equality with strings" do
      xml = "<values><de>Test</de><en>Test</en></values>"
      localized = Cashctrl::LocalizedString.new(xml)

      assert_equal localized, "Test"
    end

    it "compares equality with other LocalizedStrings" do
      xml1 = "<values><de>Test</de><en>Test</en></values>"
      xml2 = "<values><de>Test</de><en>Test</en></values>"
      xml3 = "<values><de>Different</de><en>Different</en></values>"

      localized1 = Cashctrl::LocalizedString.new(xml1)
      localized2 = Cashctrl::LocalizedString.new(xml2)
      localized3 = Cashctrl::LocalizedString.new(xml3)

      assert_equal localized1, localized2
      refute_equal localized1, localized3
    end

    it "responds to locale methods" do
      xml = "<values><de>Deutsch</de><en>English</en></values>"
      localized = Cashctrl::LocalizedString.new(xml)

      assert localized.respond_to?(:de)
      assert localized.respond_to?(:en)
      refute localized.respond_to?(:nonexistent)
    end

    it "returns raw XML via raw method" do
      xml = "<values><de>Deutsch</de><en>English</en></values>"
      localized = Cashctrl::LocalizedString.new(xml)

      assert_equal xml, localized.raw
    end

    it "parses via class method" do
      xml = "<values><de>Deutsch</de></values>"
      plain = "Plain string"

      parsed_localized = Cashctrl::LocalizedString.parse(xml)
      parsed_plain = Cashctrl::LocalizedString.parse(plain)

      assert_instance_of Cashctrl::LocalizedString, parsed_localized
      assert_equal "Plain string", parsed_plain
    end
  end
end
