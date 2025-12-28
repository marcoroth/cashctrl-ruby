# frozen_string_literal: true

require "test_helper"

class CashctrlTest < Minitest::Spec
  after { Cashctrl.reset! }

  it "has a version number" do
    refute_nil ::Cashctrl::VERSION
  end

  it "configures the client" do
    Cashctrl.reset!

    Cashctrl.configure do |config|
      config.org = "testorg"
      config.api_key = "testkey"
      config.language = "de"
    end

    assert_equal "testorg", Cashctrl.configuration.org
    assert_equal "testkey", Cashctrl.configuration.api_key
    assert_equal "de", Cashctrl.configuration.language
    assert_equal "https://testorg.cashctrl.com/api/v1", Cashctrl.configuration.base_url
  end

  it "validates configuration" do
    config = Cashctrl::Configuration.new

    assert_raises(Cashctrl::ConfigurationError) { config.validate! }

    config.org = "testorg"
    assert_raises(Cashctrl::ConfigurationError) { config.validate! }

    config.api_key = "testkey"
    assert config.validate!
  end

  it "initializes a client with options" do
    client = Cashctrl::Client.new(org: "myorg", api_key: "mykey", language: "fr")

    assert_equal "myorg", client.config.org
    assert_equal "mykey", client.config.api_key
    assert_equal "fr", client.config.language
  end

  it "defines error classes" do
    assert Cashctrl::Error < StandardError
    assert Cashctrl::ConfigurationError < Cashctrl::Error
    assert Cashctrl::AuthenticationError < Cashctrl::Error
    assert Cashctrl::NotFoundError < Cashctrl::Error
    assert Cashctrl::RateLimitError < Cashctrl::Error
    assert Cashctrl::ValidationError < Cashctrl::Error
    assert Cashctrl::ServerError < Cashctrl::Error
  end

  it "defines resource API paths" do
    assert_equal "account", Cashctrl::Resources::Account.api_path
    assert_equal "person", Cashctrl::Resources::Person.api_path
    assert_equal "order", Cashctrl::Resources::Order.api_path
    assert_equal "journal", Cashctrl::Resources::Journal.api_path
    assert_equal "currency", Cashctrl::Resources::Currency.api_path
    assert_equal "tax", Cashctrl::Resources::Tax.api_path
  end
end
