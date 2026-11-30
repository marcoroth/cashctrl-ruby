# frozen_string_literal: true

require "test_helper"

class IncludesTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  def api(path, org: "testorg")
    "https://#{org}.cashctrl.com/api/v1/#{path}"
  end

  def json(body)
    { status: 200, body: body.to_json, headers: { "Content-Type" => "application/json" } }
  end

  def stub_list(path, data, org: "testorg")
    stub_request(:get, api("#{path}/list.json", org: org))
      .with(query: hash_including({}))
      .to_return(json("data" => data, "total" => data.size))
  end

  describe "has_many" do
    it "returns a relation filtered by the foreign key" do
      person = CashCtrl::Models::Person.new({ "id" => 7 }, resource: CashCtrl::Resources::Person.with_client(CashCtrl.client))
      stub = stub_request(:get, api("order/list.json"))
             .with(query: hash_including(
               "filter" => [{ comparison: "eq", field: "associateId", value: 7 }].to_json, "limit" => "1"
             )
                  )
             .to_return(json("data" => [{ "id" => 3 }], "total" => 4))

      assert_instance_of CashCtrl::Relation, person.orders
      assert_equal 4, person.orders.count
      assert_requested stub
    end

    it "chains further conditions" do
      person = CashCtrl::Models::Person.new({ "id" => 7 })
      stub = stub_request(:get, api("journal/list.json"))
             .with(query: hash_including(
               "fiscalPeriodId" => "25",
               "filter" => [{ comparison: "eq", field: "associateId", value: 7 }].to_json
             )
                  )
             .to_return(json("data" => [], "total" => 0))

      person.journals.where(fiscal_period_id: 25).to_a

      assert_requested stub
    end

    it "uses the client of the record" do
      client = CashCtrl::Client.new(org: "otherorg", api_key: "otherkey")
      stub_request(:get, api("person/read.json", org: "otherorg")).with(query: hash_including("id" => "7"))
                                                                  .to_return(json("success" => true, "data" => { "id" => 7 }))
      stub = stub_list("order", [], org: "otherorg")

      client.people.find(7).orders.to_a

      assert_requested stub
    end
  end

  describe "includes" do
    it "loads each distinct associated record once" do
      stub_list("order", [{ "id" => 1, "associateId" => 7 }, { "id" => 2, "associateId" => 7 }, { "id" => 3, "associateId" => 8 }])
      ada = stub_request(:get, api("person/read.json")).with(query: hash_including("id" => "7"))
                                                       .to_return(json("success" => true, "data" => { "id" => 7, "firstName" => "Ada" }))
      grace = stub_request(:get, api("person/read.json")).with(query: hash_including("id" => "8"))
                                                         .to_return(json("success" => true, "data" => { "id" => 8, "firstName" => "Grace" }))

      orders = CashCtrl::Order.includes(:associate).to_a

      assert_equal(["Ada", "Ada", "Grace"], orders.map { |order| order.associate.first_name })
      assert_requested ada, times: 1
      assert_requested grace, times: 1
    end

    it "loads lookup tables with one list request" do
      stub_list("journal", [{ "id" => 9, "debitId" => 22, "creditId" => 3 }, { "id" => 10, "debitId" => 3, "creditId" => 42 }])
      accounts = stub_list("account", [{ "id" => 3, "number" => "1020" }, { "id" => 22, "number" => "6500" }, { "id" => 42, "number" => "3200" }])

      journals = CashCtrl::Journal.includes(:debit, :credit).to_a

      assert_equal([["6500", "1020"], ["1020", "3200"]], journals.map { |journal| [journal.debit.number, journal.credit.number] })
      assert_requested accounts, times: 1
      assert_not_requested :get, %r{account/read\.json}
    end

    it "loads categories as a lookup table" do
      stub_list("person", [{ "id" => 7, "categoryId" => 2 }])
      categories = stub_list("person/category", [{ "id" => 2, "name" => "Customers" }])

      assert_equal "Customers", CashCtrl::Person.includes(:category).first.category.name
      assert_requested categories, times: 1
    end

    it "keeps missing records as nil without asking again" do
      stub_list("order", [{ "id" => 1, "associateId" => 99 }])
      missing = stub_request(:get, api("person/read.json")).with(query: hash_including("id" => "99"))
                                                           .to_return(json("success" => false, "errorMessage" => "Gone", "data" => nil))

      order = CashCtrl::Order.includes(:associate).first

      assert_nil order.associate
      assert_requested missing, times: 1
    end

    it "preloads records yielded in batches" do
      stub_list("order", [{ "id" => 1, "associateId" => 7 }])
      stub_request(:get, api("person/read.json")).with(query: hash_including("id" => "7"))
                                                 .to_return(json("success" => true, "data" => { "id" => 7, "firstName" => "Ada" }))

      CashCtrl::Order.includes(:associate).find_each do |order|
        assert_equal "Ada", order.associate.first_name
      end
    end

    it "rejects unknown associations" do
      assert_raises(ArgumentError) { CashCtrl::Order.includes(:nothing) }
    end
  end
end
