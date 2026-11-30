# frozen_string_literal: true

require "test_helper"

class SnakeCaseTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  def stub_json(method, path, body: nil, query: nil, response_body: { "success" => true })
    request = stub_request(method, %r{https://testorg\.cashctrl\.com/api/v1/#{Regexp.escape(path)}})
    request = request.with(body: hash_including(body)) if body
    request = request.with(query: hash_including(query)) if query
    request.to_return(status: 200, body: response_body.to_json, headers: { "Content-Type" => "application/json" })
  end

  it "camelizes snake_case attributes on create" do
    stub = stub_json(:post, "journal/create.json",
      body: { "dateAdded" => "2024-01-15", "debitId" => "1", "creditId" => "2", "amount" => "100.0" }
    )

    CashCtrl::Journal.create(date_added: "2024-01-15", debit_id: 1, credit_id: 2, amount: 100.0)

    assert_requested stub
  end

  it "camelizes snake_case attributes on update" do
    stub_json(:get, "person/read.json", query: { "id" => "5" }, response_body: { "success" => true, "data" => { "id" => 5 } })
    stub = stub_json(:post, "person/update.json",
      body: { "id" => "5", "firstName" => "Ada", "lastName" => "Lovelace", "categoryId" => "3" }
    )

    CashCtrl::Person.update(id: 5, first_name: "Ada", last_name: "Lovelace", category_id: 3)

    assert_requested stub
  end

  it "keeps camelCase keys unchanged" do
    stub = stub_json(:post, "person/create.json", body: { "firstName" => "Ada", "categoryId" => "3" })

    CashCtrl::Person.create(firstName: "Ada", categoryId: 3)

    assert_requested stub
  end

  it "keeps JSON encoding for arrays and hashes" do
    items = [{ "accountId" => 1, "debit" => 50 }, { "accountId" => 2, "credit" => 50 }]
    stub = stub_json(:post, "journal/create.json", body: { "items" => items.to_json, "dateAdded" => "2024-01-15" })

    CashCtrl::Journal.create(date_added: "2024-01-15", items: items)

    assert_requested stub
  end

  it "camelizes list filters" do
    stub = stub_json(:get, "person/list.json",
      query: { "categoryId" => "3", "onlyActive" => "true" },
      response_body: { "data" => [], "total" => 0 }
    )

    CashCtrl::Person.list(category_id: 3, only_active: true)

    assert_requested stub
  end

  it "camelizes filters when fetching all pages" do
    stub = stub_json(:get, "journal/list.json",
      query: { "fiscalPeriodId" => "2", "start" => "0", "limit" => "100" },
      response_body: { "data" => [], "total" => 0 }
    )

    CashCtrl::Journal.where(fiscal_period_id: 2).to_a

    assert_requested stub
  end

  it "camelizes export filters" do
    stub_request(:get, "https://testorg.cashctrl.com/api/v1/person/list.csv")
      .with(query: hash_including("categoryId" => "3"))
      .to_return(status: 200, body: "id;name")

    assert_equal "id;name", CashCtrl::Person.list_csv(category_id: 3)
  end
end
