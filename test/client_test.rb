# frozen_string_literal: true

require "test_helper"

class ClientTest < Minitest::Spec
  describe "Client" do
    it "initializes with org and api_key" do
      client = CashCtrl::Client.new(org: "myorg", api_key: "mykey")

      assert_equal "myorg", client.config.org
      assert_equal "mykey", client.config.api_key
      assert_equal "en", client.config.language
    end

    it "initializes with custom language" do
      client = CashCtrl::Client.new(org: "myorg", api_key: "mykey", language: "de")

      assert_equal "de", client.config.language
    end

    it "provides resource accessors" do
      client = CashCtrl::Client.new(org: "myorg", api_key: "mykey")

      assert_instance_of CashCtrl::Resources::Account, client.accounts
      assert_instance_of CashCtrl::Resources::Person, client.people
      assert_instance_of CashCtrl::Resources::Order, client.orders
      assert_instance_of CashCtrl::Resources::Journal, client.journals
      assert_instance_of CashCtrl::Resources::Currency, client.currencies
      assert_instance_of CashCtrl::Resources::Tax, client.taxes
    end

    it "provides nested resource accessors" do
      client = CashCtrl::Client.new(org: "myorg", api_key: "mykey")

      assert_instance_of CashCtrl::Resources::Account::Category, client.account_categories
      assert_instance_of CashCtrl::Resources::Account::CostCenter, client.account_cost_centers
      assert_instance_of CashCtrl::Resources::Person::Category, client.person_categories
      assert_instance_of CashCtrl::Resources::Order::Category, client.order_categories
      assert_instance_of CashCtrl::Resources::Account::Bank, client.account_banks
      assert_instance_of CashCtrl::Resources::Inventory::Article, client.inventory_articles
      assert_instance_of CashCtrl::Resources::Salary::Statement, client.salary_statements
      assert_instance_of CashCtrl::Resources::File::Category, client.file_categories
    end

    it "provides an accessor for every resource" do
      client = CashCtrl::Client.new(org: "myorg", api_key: "mykey")

      CashCtrl::Client::RESOURCES.each_key do |name|
        assert_kind_of CashCtrl::Resources::Base, client.public_send(name)
        assert_equal client, client.public_send(name).client
      end
    end

    it "passes client to resource instances" do
      client = CashCtrl::Client.new(org: "myorg", api_key: "mykey")
      accounts = client.accounts

      assert_equal client, accounts.client
    end

    it "validates configuration before making requests" do
      client = CashCtrl::Client.new(org: nil, api_key: nil)

      assert_raises(CashCtrl::ConfigurationError) do
        client.connection
      end
    end
  end

  describe "Client requests" do
    before do
      setup_test_client
    end

    after do
      CashCtrl.reset!
    end

    it "encodes array and hash params as JSON" do
      stub = stub_request(:post, "https://testorg.cashctrl.com/api/v1/journal/create.json")
             .with(body: hash_including("items" => '[{"accountId":1,"debit":500}]', "title" => "Entry", "lang" => "en"))
             .to_return(status: 200, body: { "success" => true }.to_json, headers: { "Content-Type" => "application/json" })

      CashCtrl.client.post("journal/create.json", items: [{ accountId: 1, debit: 500 }], title: "Entry")

      assert_requested stub
    end

    it "encodes decimals and dates as plain values" do
      stub = stub_request(:post, "https://testorg.cashctrl.com/api/v1/journal/update.json")
             .with(body: hash_including("amount" => "42.5", "dateAdded" => "2028-01-15", "created" => "2028-01-15 10:30:00"))
             .to_return(status: 200, body: { "success" => true }.to_json, headers: { "Content-Type" => "application/json" })

      CashCtrl.client.post(
        "journal/update.json",
        amount: BigDecimal("42.50"), dateAdded: Date.new(2028, 1, 15), created: Time.new(2028, 1, 15, 10, 30, 0)
      )

      assert_requested stub
    end

    it "raises PermissionError on 403" do
      stub_cashctrl_request(:get, "account/list.json", response_body: {}, status: 403)

      assert_raises(CashCtrl::PermissionError) do
        CashCtrl.client.get("account/list.json")
      end
    end

    it "follows redirects for raw downloads" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/file/get}).to_return(
        status: 302, headers: { "Location" => "https://storage.example.com/file.pdf" }
      )
      stub_request(:get, "https://storage.example.com/file.pdf").to_return(status: 200, body: "%PDF-1.4")

      assert_equal "%PDF-1.4", CashCtrl.client.get_raw("file/get", id: 1)
    end

    it "uploads raw content with PUT" do
      stub = stub_request(:put, "https://storage.example.com/upload")
             .with(body: "content", headers: { "Content-Type" => "application/pdf" })
             .to_return(status: 200)

      CashCtrl.client.put_raw("https://storage.example.com/upload", "content", content_type: "application/pdf")

      assert_requested stub
    end

    it "raises when an upload fails" do
      stub_request(:put, "https://storage.example.com/upload").to_return(status: 403)

      assert_raises(CashCtrl::Error) do
        CashCtrl.client.put_raw("https://storage.example.com/upload", "content")
      end
    end
  end
end
