# frozen_string_literal: true

require "test_helper"

class CreateTest < Minitest::Spec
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

  def stub_invalid_create
    stub_request(:post, api("person/create.json")).to_return(
      json("success" => false, "errors" => [{ "field" => "lastName", "message" => "This field cannot be empty." }])
    )
  end

  it "returns the created record read back via insertId" do
    create = stub_request(:post, api("person/create.json"))
             .with(body: { "firstName" => "Ada", "lastName" => "Lovelace", "lang" => "en" })
             .to_return(json("success" => true, "insertId" => 42, "message" => "Person saved"))
    read = stub_request(:get, api("person/read.json"))
           .with(query: { "id" => "42", "lang" => "en" })
           .to_return(json("success" => true, "data" => { "id" => 42, "firstName" => "Ada", "nr" => "P-42" }))

    person = CashCtrl::Person.create(first_name: "Ada", last_name: "Lovelace")

    assert_requested create
    assert_requested read
    assert_instance_of CashCtrl::Models::Person, person
    assert_predicate person, :persisted?
    assert_equal 42, person.id
    assert_equal "P-42", person.nr
    assert_equal({ "success" => true, "insertId" => 42, "message" => "Person saved" }, person.response)
    assert_equal({ "id" => 42, "firstName" => "Ada", "nr" => "P-42" }, person.raw_data)
  end

  it "returns an unsaved record with errors when CashCtrl rejects it" do
    stub_invalid_create

    person = CashCtrl::Person.create(first_name: "Ada")

    assert_predicate person, :new_record?
    assert_equal ["This field cannot be empty."], person.errors[:last_name]
    assert_not_requested :get, %r{person/read\.json}
  end

  it "raises from create!" do
    stub_invalid_create

    error = assert_raises(CashCtrl::ValidationError) { CashCtrl::Person.create!(first_name: "Ada") }

    assert_equal "Ada", error.record.first_name
  end

  it "returns the record from create! when it succeeds" do
    stub_request(:post, api("tax/create.json")).to_return(json("success" => true, "insertId" => 3))
    stub_request(:get, api("tax/read.json")).with(query: hash_including("id" => "3"))
                                            .to_return(json("success" => true, "data" => { "id" => 3 }))

    assert_equal 3, CashCtrl::Tax.create!(name: "VAT", percentage: 8.1).id
  end

  it "keeps returning the response for resources without read" do
    stub = stub_request(:post, api("fiscalperiod/task/create.json"))
           .with(body: hash_including("name" => "Close books", "fiscalPeriodId" => "2"))
           .to_return(json("success" => true, "insertId" => 8))

    result = CashCtrl::FiscalPeriod::Task.create(name: "Close books", fiscal_period_id: 2)

    assert_requested stub
    assert_equal({ "success" => true, "insertId" => 8 }, result)
  end

  it "exposes the update response on the updated record" do
    stub_request(:get, api("person/read.json")).with(query: hash_including("id" => "5"))
                                               .to_return(json("success" => true, "data" => { "id" => 5 }))
    stub_request(:post, api("person/update.json")).to_return(json("success" => true, "message" => "Person saved"))

    person = CashCtrl::Person.update(id: 5, first_name: "Ada")

    assert_equal "Person saved", person.response["message"]
  end
end
