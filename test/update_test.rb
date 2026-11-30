# frozen_string_literal: true

require "test_helper"

class UpdateTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  def api(path)
    "https://testorg.cashctrl.com/api/v1/#{path}"
  end

  def json(body)
    { status: 200, body: body.to_json, headers: { "Content-Type" => "application/json" } }
  end

  def stub_read(path, data)
    stub_request(:get, api("#{path}/read.json"))
      .with(query: hash_including("id" => data["id"].to_s))
      .to_return(json("success" => true, "data" => data))
  end

  let(:person) do
    {
      "id" => 5,
      "firstName" => "Ada",
      "lastName" => "Lovelace",
      "categoryId" => 3,
      "notes" => "Mathematician",
      "createdBy" => "admin",
      "attachments" => [{ "fileId" => 1 }],
    }
  end

  it "keeps the fields that are left out" do
    read = stub_read("person", person)
    update = stub_request(:post, api("person/update.json"))
             .with(body: {
               "id" => "5",
               "firstName" => "Ada",
               "lastName" => "Hopper",
               "categoryId" => "3",
               "notes" => "Mathematician",
               "lang" => "en",
             }
                  )
             .to_return(json("success" => true))

    result = CashCtrl::Person.update(id: 5, last_name: "Hopper")

    assert_instance_of CashCtrl::Models::Person, result
    assert_requested update
    assert_requested read, times: 2
  end

  it "clears a field that is set to nil" do
    stub_read("person", person)
    update = stub_request(:post, api("person/update.json"))
             .with(body: hash_including("notes" => ""))
             .to_return(json("success" => true))

    CashCtrl::Person.update(id: 5, notes: nil)

    assert_requested update
  end

  it "resends journal items" do
    items = [{ "accountId" => 1, "debit" => 50 }, { "accountId" => 2, "credit" => 50 }]
    stub_read("journal", { "id" => 9, "title" => "Split", "dateAdded" => "2024-01-15", "items" => items })
    update = stub_request(:post, api("journal/update.json"))
             .with(body: {
               "id" => "9",
               "title" => "Split payment",
               "dateAdded" => "2024-01-15",
               "items" => items.to_json,
               "lang" => "en",
             }
                  )
             .to_return(json("success" => true))

    CashCtrl::Journal.update(id: 9, title: "Split payment")

    assert_requested update
  end

  it "does not send items for simple journal entries" do
    stub_read("journal", {
      "id" => 7, "debitId" => 22, "creditId" => 3, "amount" => 42.5, "dateAdded" => "2028-01-15", "items" => []
    }
    )
    update = stub_request(:post, api("journal/update.json"))
             .with(body: {
               "id" => "7",
               "debitId" => "22",
               "creditId" => "3",
               "amount" => "42.5",
               "dateAdded" => "2028-01-15",
               "title" => "Simple updated",
               "lang" => "en",
             }
                  )
             .to_return(json("success" => true))

    CashCtrl::Journal.update(id: 7, title: "Simple updated")

    assert_requested update
  end

  it "resends order items" do
    items = [{ "accountId" => 100, "name" => "Service", "unitPrice" => 100 }]
    stub_read("order", { "id" => 4, "associateId" => 1, "categoryId" => 2, "items" => items })
    update = stub_request(:post, api("order/update.json"))
             .with(body: hash_including("id" => "4", "notes" => "Thanks", "items" => items.to_json))
             .to_return(json("success" => true))

    CashCtrl::Order.update(id: 4, notes: "Thanks")

    assert_requested update
  end

  it "resolves debit and credit accounts" do
    stub_read("journal", { "id" => 9, "debitId" => 1, "creditId" => 2, "amount" => "10" })
    stub_request(:get, api("account/list.json")).with(query: hash_including({})).to_return(
      json("data" => [{ "id" => 22, "number" => "6500" }], "total" => 1)
    )
    update = stub_request(:post, api("journal/update.json"))
             .with(body: hash_including("id" => "9", "debitId" => "22", "creditId" => "2"))
             .to_return(json("success" => true))

    CashCtrl::Journal.update(id: 9, debit: "6500")

    assert_requested update
  end

  it "returns the record with errors when the update fails" do
    read = stub_read("person", person)
    stub_request(:post, api("person/update.json")).to_return(
      json("success" => false, "errors" => [{ "field" => "lastName", "message" => "Too long." }])
    )

    result = CashCtrl::Person.update(id: 5, last_name: "x" * 300)

    assert_equal ["Too long."], result.errors[:last_name]
    assert_predicate result, :changed?
    assert_requested read, times: 1
  end

  it "raises from update!" do
    stub_read("person", person)
    stub_request(:post, api("person/update.json")).to_return(
      json("success" => false, "errors" => [{ "field" => "lastName", "message" => "Too long." }])
    )

    error = assert_raises(CashCtrl::ValidationError) { CashCtrl::Person.update!(id: 5, last_name: "x" * 300) }

    assert_equal ["Too long."], error.record.errors[:last_name]
  end

  it "sends only the given fields with replace" do
    update = stub_request(:post, api("person/update.json"))
             .with(body: { "id" => "5", "firstName" => "Grace", "lang" => "en" })
             .to_return(json("success" => true))

    result = CashCtrl::Person.replace(id: 5, first_name: "Grace")

    assert result["success"]
    assert_requested update
  end
end
