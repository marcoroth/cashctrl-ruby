# frozen_string_literal: true

require "test_helper"

class ApiTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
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

      accounts = CashCtrl::Account.list

      assert_instance_of CashCtrl::Collection, accounts
      assert_equal 2, accounts.count
      assert_instance_of CashCtrl::Models::Account, accounts.first
      assert_equal "1000", accounts.first.number
    end

    it "reads single account" do
      stub_cashctrl_request(:get, "account/read.json",
        response_body: {
          "data" => { "id" => 1, "number" => "1000", "name" => "Cash" },
        }
      )

      account = CashCtrl::Account.read(id: 1)

      assert_instance_of CashCtrl::Models::Account, account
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

      stub_cashctrl_request(:get, "account/read.json",
        response_body: { "success" => true, "data" => { "id" => 123, "number" => "2000", "name" => "New Account" } }
      )

      result = CashCtrl::Account.create(number: "2000", name: "New Account", categoryId: 1)

      assert_equal 123, result.id
      assert_equal "New Account", result.name
      assert_equal 123, result.response["insertId"]
    end

    it "updates account" do
      stub_cashctrl_request(:get, "account/read.json", response_body: { "success" => true, "data" => { "id" => 1, "name" => "Cash", "number" => "1000" } })
      update = stub_request(:post, "https://testorg.cashctrl.com/api/v1/account/update.json")
               .with(body: hash_including({ "id" => "1", "name" => "Updated Name" }))
               .to_return(status: 200, body: { "success" => true }.to_json, headers: { "Content-Type" => "application/json" })

      result = CashCtrl::Account.update(id: 1, name: "Updated Name")

      assert_instance_of CashCtrl::Models::Account, result
      assert_requested update
    end

    it "deletes accounts" do
      stub_cashctrl_request(:post, "account/delete.json", response_body: { "success" => true })

      result = CashCtrl::Account.delete(ids: [1, 2])

      assert result["success"]
    end

    it "supports first shortcut" do
      stub_cashctrl_request(:get, "account/list.json",
        response_body: {
          "data" => [{ "id" => 1, "number" => "1000" }],
          "total" => 1,
        }
      )

      account = CashCtrl::Account.first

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

      account = CashCtrl::Account.last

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

      account = CashCtrl::Account.find_by_number("1100")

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

      persons = CashCtrl::Person.list

      assert_equal 1, persons.count
      assert_instance_of CashCtrl::Models::Person, persons.first
      assert_equal "John", persons.first.first_name
    end
  end

  describe "Client instance" do
    it "uses client instance for API calls" do
      client = CashCtrl::Client.new(org: "testorg", api_key: "testkey")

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

      assert_raises(CashCtrl::AuthenticationError) do
        CashCtrl::Account.list
      end
    end

    it "raises NotFoundError on 404" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/account/read\.json}).to_return(
        status: 404, body: "{}", headers: { "Content-Type" => "application/json" }
      )

      assert_raises(CashCtrl::NotFoundError) do
        CashCtrl::Account.read(id: 999)
      end
    end

    it "raises RateLimitError on 429" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/account/list\.json}).to_return(
        status: 429, body: "{}", headers: { "Content-Type" => "application/json" }
      )

      assert_raises(CashCtrl::RateLimitError) do
        CashCtrl::Account.list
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

      error = assert_raises(CashCtrl::ValidationError) do
        CashCtrl::Account.create!(number: "1000")
      end

      assert_includes error.message, "Validation failed"
    end

    it "names the fields in ValidationError when there is no message" do
      stub_cashctrl_request(:post, "journal/create.json",
        response_body: {
          "success" => false,
          "errors" => [
            { "field" => "dateAdded", "message" => "This field cannot be empty." },
            { "field" => "amount", "message" => "This field cannot be empty." },
          ],
        }
      )

      error = assert_raises(CashCtrl::ValidationError) do
        CashCtrl::Journal.create!(title: "Incomplete")
      end

      assert_equal "dateAdded: This field cannot be empty., amount: This field cannot be empty.", error.message
      assert_equal 2, error.errors.size
    end

    it "raises ServerError on 5xx" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/account/list\.json}).to_return(
        status: 500, body: "{}", headers: { "Content-Type" => "application/json" }
      )

      assert_raises(CashCtrl::ServerError) do
        CashCtrl::Account.list
      end
    end
  end
end
