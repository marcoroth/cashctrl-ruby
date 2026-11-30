# frozen_string_literal: true

require "test_helper"

class CashCtrlTest < Minitest::Spec
  after { CashCtrl.reset! }

  it "has a version number" do
    refute_nil ::CashCtrl::VERSION
  end

  it "configures the client" do
    CashCtrl.reset!

    CashCtrl.configure do |config|
      config.org = "testorg"
      config.api_key = "testkey"
      config.language = "de"
    end

    assert_equal "testorg", CashCtrl.configuration.org
    assert_equal "testkey", CashCtrl.configuration.api_key
    assert_equal "de", CashCtrl.configuration.language
    assert_equal "https://testorg.cashctrl.com/api/v1", CashCtrl.configuration.base_url
  end

  it "validates configuration" do
    config = CashCtrl::Configuration.new

    assert_raises(CashCtrl::ConfigurationError) { config.validate! }

    config.org = "testorg"
    assert_raises(CashCtrl::ConfigurationError) { config.validate! }

    config.api_key = "testkey"
    assert config.validate!
  end

  it "initializes a client with options" do
    client = CashCtrl::Client.new(org: "myorg", api_key: "mykey", language: "fr")

    assert_equal "myorg", client.config.org
    assert_equal "mykey", client.config.api_key
    assert_equal "fr", client.config.language
  end

  it "defines error classes" do
    assert CashCtrl::Error < StandardError
    assert CashCtrl::ConfigurationError < CashCtrl::Error
    assert CashCtrl::AuthenticationError < CashCtrl::Error
    assert CashCtrl::NotFoundError < CashCtrl::Error
    assert CashCtrl::RateLimitError < CashCtrl::Error
    assert CashCtrl::ValidationError < CashCtrl::Error
    assert CashCtrl::ServerError < CashCtrl::Error
  end

  it "defines resource API paths" do
    assert_equal "account", CashCtrl::Resources::Account.api_path
    assert_equal "person", CashCtrl::Resources::Person.api_path
    assert_equal "order", CashCtrl::Resources::Order.api_path
    assert_equal "journal", CashCtrl::Resources::Journal.api_path
    assert_equal "currency", CashCtrl::Resources::Currency.api_path
    assert_equal "tax", CashCtrl::Resources::Tax.api_path
  end
end
