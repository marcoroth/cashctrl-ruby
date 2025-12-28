# frozen_string_literal: true

require "test_helper"

class ApiTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    Cashctrl.reset!
  end

  describe "Account API" do
    it "lists accounts" do
      stub_cashctrl_request(:get, "account/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "number" => "1000", "name" => "Cash" },
            { "id" => 2, "number" => "1100", "name" => "Bank" },
          ],
          "total" => 2,
        }
      )

      accounts = Cashctrl::Account.list

      assert_instance_of Cashctrl::Collection, accounts
      assert_equal 2, accounts.count
      assert_instance_of Cashctrl::Models::Account, accounts.first
      assert_equal "1000", accounts.first.number
    end

    it "reads single account" do
      stub_cashctrl_request(:get, "account/read.json",
        response_body: {
          "data" => { "id" => 1, "number" => "1000", "name" => "Cash" },
        }
      )

      account = Cashctrl::Account.read(id: 1)

      assert_instance_of Cashctrl::Models::Account, account
      assert_equal 1, account.id
      assert_equal "Cash", account.name
    end

    it "creates account" do
      stub_cashctrl_request(:post, "account/create.json",
        response_body: {
          "success" => true,
          "insertId" => 123,
        }
      )

      result = Cashctrl::Account.create(number: "2000", name: "New Account", categoryId: 1)

      assert_equal 123, result["insertId"]
    end

    it "updates account" do
      stub_cashctrl_request(:post, "account/update.json", response_body: { "success" => true })

      result = Cashctrl::Account.update(id: 1, name: "Updated Name")

      assert result["success"]
    end

    it "deletes accounts" do
      stub_cashctrl_request(:post, "account/delete.json", response_body: { "success" => true })

      result = Cashctrl::Account.delete(ids: [1, 2])

      assert result["success"]
    end

    it "supports first shortcut" do
      stub_cashctrl_request(:get, "account/list.json",
        response_body: {
          "data" => [{ "id" => 1, "number" => "1000" }],
          "total" => 1,
        }
      )

      account = Cashctrl::Account.first

      assert_equal 1, account.id
    end

    it "supports last shortcut" do
      stub_cashctrl_request(:get, "account/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "number" => "1000" },
            { "id" => 2, "number" => "1100" },
          ],
          "total" => 2,
        }
      )

      account = Cashctrl::Account.last

      assert_equal 2, account.id
    end

    it "finds account by number" do
      stub_cashctrl_request(:get, "account/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "number" => "1000", "name" => "Cash" },
            { "id" => 2, "number" => "1100", "name" => "Bank" },
          ],
          "total" => 2,
        }
      )

      account = Cashctrl::Account.find_by_number("1100")

      assert_equal 2, account.id
      assert_equal "Bank", account.name
    end
  end

  describe "Person API" do
    it "lists persons" do
      stub_cashctrl_request(:get, "person/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "firstName" => "John", "lastName" => "Doe" },
          ],
          "total" => 1,
        }
      )

      persons = Cashctrl::Person.list

      assert_equal 1, persons.count
      assert_instance_of Cashctrl::Models::Person, persons.first
      assert_equal "John", persons.first.first_name
    end
  end

  describe "Client instance" do
    it "uses client instance for API calls" do
      client = Cashctrl::Client.new(org: "testorg", api_key: "testkey")

      stub_cashctrl_request(:get, "account/list.json",
        response_body: {
          "data" => [{ "id" => 1, "number" => "1000" }],
          "total" => 1,
        }
      )

      accounts = client.accounts.list

      assert_equal 1, accounts.count
    end
  end

  describe "Error handling" do
    it "raises AuthenticationError on 401" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/account/list\.json}).to_return(
        status: 401, body: "{}", headers: { "Content-Type" => "application/json" }
      )

      assert_raises(Cashctrl::AuthenticationError) do
        Cashctrl::Account.list
      end
    end

    it "raises NotFoundError on 404" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/account/read\.json}).to_return(
        status: 404, body: "{}", headers: { "Content-Type" => "application/json" }
      )

      assert_raises(Cashctrl::NotFoundError) do
        Cashctrl::Account.read(id: 999)
      end
    end

    it "raises RateLimitError on 429" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/account/list\.json}).to_return(
        status: 429, body: "{}", headers: { "Content-Type" => "application/json" }
      )

      assert_raises(Cashctrl::RateLimitError) do
        Cashctrl::Account.list
      end
    end

    it "raises ValidationError on success:false" do
      stub_cashctrl_request(:post, "account/create.json",
        response_body: {
          "success" => false,
          "message" => "Validation failed",
          "errors" => [{ "field" => "name", "message" => "Name is required" }],
        }
      )

      error = assert_raises(Cashctrl::ValidationError) do
        Cashctrl::Account.create(number: "1000")
      end

      assert_includes error.message, "Validation failed"
    end

    it "raises ServerError on 5xx" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/account/list\.json}).to_return(
        status: 500, body: "{}", headers: { "Content-Type" => "application/json" }
      )

      assert_raises(Cashctrl::ServerError) do
        Cashctrl::Account.list
      end
    end
  end
end
