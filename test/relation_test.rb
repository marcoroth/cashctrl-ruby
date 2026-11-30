# frozen_string_literal: true

require "test_helper"

class RelationTest < Minitest::Spec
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

  def people(range, total: nil)
    { "data" => range.map { |i| { "id" => i, "firstName" => "Person #{i}" } }, "total" => total || range.size }
  end

  def stub_list(query, body)
    stub_request(:get, api("person/list.json")).with(query: query.merge("lang" => "en")).to_return(json(body))
  end

  def eq(field, value)
    { "comparison" => "eq", "field" => field, "value" => value }
  end

  describe "where" do
    it "turns equality conditions into a filter" do
      stub = stub_list(
        { "filter" => [eq("lastName", "Lovelace"), eq("isCustomer", true)].to_json, "start" => "0", "limit" => "100" },
        people(1..1)
      )

      result = CashCtrl::Person.where(last_name: "Lovelace", is_customer: true).to_a

      assert_requested stub
      assert_equal [1], result.map(&:id)
    end

    it "passes list parameters through" do
      stub = stub_list(
        { "query" => "ada", "categoryId" => "3", "onlyActive" => "true", "start" => "0", "limit" => "100" },
        people(1..1)
      )

      CashCtrl::Person.where(query: "ada", category_id: 3, only_active: true).to_a

      assert_requested stub
    end

    it "merges chained conditions" do
      stub = stub_list(
        { "categoryId" => "3", "filter" => [eq("lastName", "Lovelace"), eq("city", "London")].to_json,
          "start" => "0", "limit" => "100" },
        people(1..1)
      )

      CashCtrl::Person.where(last_name: "Lovelace").where(category_id: 3).where(city: "London").to_a

      assert_requested stub
    end

    it "accepts a filter hash and raw filters" do
      raw = { "comparison" => "like", "field" => "firstName", "value" => "Ad" }
      stub = stub_list(
        { "filter" => [eq("lastName", "Lovelace"), raw].to_json, "start" => "0", "limit" => "100" },
        people(1..1)
      )

      CashCtrl::Person.where(filter: { last_name: "Lovelace" }).where(filter: [raw]).to_a

      assert_requested stub
    end

    it "passes the order type through" do
      stub = stub_request(:get, api("order/list.json"))
             .with(query: hash_including("type" => "PURCHASE", "categoryId" => "4"))
             .to_return(json("data" => [], "total" => 0))

      CashCtrl::Order.where(type: "PURCHASE", category_id: 4).to_a

      assert_requested stub
    end
  end

  describe "order, limit and offset" do
    it "sorts ascending by a field" do
      stub = stub_list({ "sort" => "dateAdded", "dir" => "ASC", "start" => "0", "limit" => "100" }, people(1..1))

      CashCtrl::Person.order(:date_added).to_a

      assert_requested stub
    end

    it "sorts in a given direction" do
      stub = stub_list({ "sort" => "lastName", "dir" => "DESC", "start" => "0", "limit" => "100" }, people(1..1))

      CashCtrl::Person.order(last_name: :desc).to_a

      assert_requested stub
    end

    it "loads one page for limit and offset" do
      stub = stub_list({ "start" => "20", "limit" => "10" }, people(21..30, total: 50))

      result = CashCtrl::Person.offset(20).limit(10).to_a

      assert_requested stub, times: 1
      assert_equal 10, result.size
    end
  end

  describe "loading" do
    it "does not request anything until it is enumerated" do
      relation = CashCtrl::Person.where(last_name: "Lovelace").order(:first_name).limit(5)

      refute_predicate relation, :loaded?
      assert_not_requested :get, %r{person/list\.json}
    end

    it "loads once" do
      stub = stub_list({ "start" => "0", "limit" => "100" }, people(1..3))
      relation = CashCtrl::Person.all

      relation.to_a
      relation.each { |person| assert person }
      relation.map(&:id)

      assert_requested stub, times: 1
      assert_predicate relation, :loaded?
    end

    it "uses the client of the resource" do
      client = CashCtrl::Client.new(org: "otherorg", api_key: "otherkey")
      stub = stub_request(:get, "https://otherorg.cashctrl.com/api/v1/person/list.json")
             .with(query: hash_including("start" => "0"))
             .to_return(json(people(1..1)))

      record = client.people.where(query: "ada").first

      assert_requested stub
      assert_equal client, record.resource.client
    end
  end

  describe "querying" do
    it "fetches a single record for first" do
      stub = stub_list({ "start" => "0", "limit" => "1" }, people(1..1, total: 40))

      assert_equal 1, CashCtrl::Person.first.id
      assert_requested stub
    end

    it "fetches several records for first(n)" do
      stub_list({ "start" => "0", "limit" => "2" }, people(1..2, total: 40))

      assert_equal [1, 2], CashCtrl::Person.first(2).map(&:id)
    end

    it "returns the last record" do
      stub_list({ "start" => "0", "limit" => "100" }, people(1..3))

      assert_equal 3, CashCtrl::Person.last.id
    end

    it "counts with the total from list.json" do
      stub = stub_list({ "filter" => [eq("city", "London")].to_json, "start" => "0", "limit" => "1" },
        people(1..1, total: 42)
      )

      assert_equal 42, CashCtrl::Person.where(city: "London").count
      assert_requested stub
    end

    it "takes offset and limit into account when counting" do
      stub_list({ "start" => "40", "limit" => "1" }, people(41..41, total: 42))

      assert_equal 2, CashCtrl::Person.offset(40).limit(10).count
    end

    it "checks whether records exist" do
      stub_list({ "filter" => [eq("city", "London")].to_json, "start" => "0", "limit" => "1" }, people(1..1))
      stub_list({ "filter" => [eq("id", 99)].to_json, "start" => "0", "limit" => "1" }, people(1...1))

      assert CashCtrl::Person.exists?(city: "London")
      refute CashCtrl::Person.exists?(99)
    end

    it "plucks attributes" do
      stub_list({ "start" => "0", "limit" => "100" }, people(1..2))

      assert_equal [1, 2], CashCtrl::Person.pluck(:id)
      assert_equal [[1, "Person 1"], [2, "Person 2"]], CashCtrl::Person.pluck(:id, :first_name)
    end

    it "finds by attributes" do
      stub_list({ "filter" => [eq("lastName", "Lovelace")].to_json, "start" => "0", "limit" => "1" }, people(7..7))

      assert_equal 7, CashCtrl::Person.find_by(last_name: "Lovelace").id
    end

    it "raises from find_by! when nothing matches" do
      stub_list({ "filter" => [eq("lastName", "Nobody")].to_json, "start" => "0", "limit" => "1" }, people(1...1))

      assert_nil CashCtrl::Person.find_by(last_name: "Nobody")
      assert_raises(CashCtrl::NotFoundError) { CashCtrl::Person.find_by!(last_name: "Nobody") }
    end
  end

  describe "batches" do
    it "yields records page by page" do
      first = stub_list({ "start" => "0", "limit" => "2" }, people(1..2, total: 3))
      second = stub_list({ "start" => "2", "limit" => "2" }, people(3..3, total: 3))

      ids = []
      CashCtrl::Person.find_each(batch_size: 2) { |person| ids << person.id }

      assert_equal [1, 2, 3], ids
      assert_requested first
      assert_requested second
    end

    it "yields batches" do
      stub_list({ "start" => "0", "limit" => "2" }, people(1..2, total: 3))
      stub_list({ "start" => "2", "limit" => "2" }, people(3..3, total: 3))

      assert_equal([[1, 2], [3]], CashCtrl::Person.in_batches(of: 2).map { |batch| batch.map(&:id) })
    end
  end

  describe "find" do
    def stub_read(id, data)
      stub_request(:get, api("person/read.json")).with(query: { "id" => id.to_s, "lang" => "en" })
                                                 .to_return(json("success" => true, "data" => data))
    end

    it "finds a record by id" do
      stub_read(5, { "id" => 5 })

      assert_equal 5, CashCtrl::Person.find(5).id
    end

    it "raises NotFoundError when the record does not exist" do
      stub_read(999_999, nil)

      assert_raises(CashCtrl::NotFoundError) { CashCtrl::Person.find(999_999) }
    end

    it "raises NotFoundError with CashCtrl's message for unknown ids" do
      stub_request(:get, api("journal/read.json")).with(query: { "id" => "999999", "lang" => "en" }).to_return(
        json("success" => false, "errorMessage" => "This book entry does not exist.", "data" => nil)
      )

      error = assert_raises(CashCtrl::NotFoundError) { CashCtrl::Journal.find(999_999) }

      assert_equal "This book entry does not exist.", error.message
    end

    it "returns an array for several ids" do
      stub_read(1, { "id" => 1 })
      stub_read(2, { "id" => 2 })

      assert_equal [1, 2], CashCtrl::Person.find(1, 2).map(&:id)
      assert_equal [1], CashCtrl::Person.find([1]).map(&:id)
    end

    it "finds within a relation" do
      stub_read(5, { "id" => 5 })

      assert_equal 5, CashCtrl::Person.where(city: "London").find(5).id
    end
  end
end
