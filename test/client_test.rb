# frozen_string_literal: true

require "test_helper"

class ClientTest < Minitest::Spec
  describe "Client" do
    it "initializes with org and api_key" do
      client = Cashctrl::Client.new(org: "myorg", api_key: "mykey")

      assert_equal "myorg", client.config.org
      assert_equal "mykey", client.config.api_key
      assert_equal "en", client.config.language
    end

    it "initializes with custom language" do
      client = Cashctrl::Client.new(org: "myorg", api_key: "mykey", language: "de")

      assert_equal "de", client.config.language
    end

    it "provides resource accessors" do
      client = Cashctrl::Client.new(org: "myorg", api_key: "mykey")

      assert_instance_of Cashctrl::Resources::Account, client.accounts
      assert_instance_of Cashctrl::Resources::Person, client.persons
      assert_instance_of Cashctrl::Resources::Order, client.orders
      assert_instance_of Cashctrl::Resources::Journal, client.journal_entries
      assert_instance_of Cashctrl::Resources::Currency, client.currencies
      assert_instance_of Cashctrl::Resources::Tax, client.taxes
    end

    it "provides nested resource accessors" do
      client = Cashctrl::Client.new(org: "myorg", api_key: "mykey")

      assert_instance_of Cashctrl::Resources::Account::Category, client.account_categories
      assert_instance_of Cashctrl::Resources::Account::CostCenter, client.account_cost_centers
      assert_instance_of Cashctrl::Resources::Person::Category, client.person_categories
      assert_instance_of Cashctrl::Resources::Order::Category, client.order_categories
    end

    it "passes client to resource instances" do
      client = Cashctrl::Client.new(org: "myorg", api_key: "mykey")
      accounts = client.accounts

      assert_equal client, accounts.client
    end

    it "validates configuration before making requests" do
      client = Cashctrl::Client.new(org: nil, api_key: nil)

      assert_raises(Cashctrl::ConfigurationError) do
        client.connection
      end
    end
  end
end
