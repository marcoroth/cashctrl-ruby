# frozen_string_literal: true

require "test_helper"

class SignaturesTest < Minitest::Spec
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

  def stub_delete(ids)
    stub_request(:post, api("person/delete.json")).with(body: { "ids" => ids, "lang" => "en" })
                                                  .to_return(json("success" => true))
  end

  def stub_read(id)
    stub_request(:get, api("person/read.json")).with(query: { "id" => id.to_s, "lang" => "en" })
                                               .to_return(json("success" => true, "data" => { "id" => id }))
  end

  describe "delete" do
    it "takes ids as arguments" do
      stub = stub_delete("1,2,3")

      assert CashCtrl::Person.delete(1, 2, 3)["success"]
      assert_requested stub
    end

    it "takes an array of ids" do
      stub = stub_delete("1,2")

      CashCtrl::Person.delete([1, 2])

      assert_requested stub
    end
  end

  describe "destroy" do
    it "loads and destroys a record" do
      stub_read(4)
      stub = stub_delete("4")

      person = CashCtrl::Person.destroy(4)

      assert_predicate person, :destroyed?
      assert_requested stub
    end

    it "destroys several records" do
      [4, 5].each { |id| stub_read(id) }
      stubs = [stub_delete("4"), stub_delete("5")]

      people = CashCtrl::Person.destroy(4, 5)

      assert(people.all?(&:destroyed?))
      stubs.each { |stub| assert_requested stub }
    end
  end

  describe "relations" do
    def stub_list
      stub_request(:get, api("person/list.json"))
        .with(query: { "filter" => [{ comparison: "eq", field: "city", value: "London" }].to_json,
                       "start" => "0", "limit" => "100", "lang" => "en" }
             )
        .to_return(json("data" => [{ "id" => 1 }, { "id" => 2 }], "total" => 2))
    end

    it "deletes all matching records in one request" do
      stub_list
      stub = stub_delete("1,2")

      CashCtrl::Person.where(city: "London").delete_all

      assert_requested stub, times: 1
    end

    it "destroys all matching records" do
      stub_list
      stubs = [stub_delete("1"), stub_delete("2")]

      people = CashCtrl::Person.where(city: "London").destroy_all

      assert(people.all?(&:destroyed?))
      stubs.each { |stub| assert_requested stub }
    end

    it "does not send a request when nothing matches" do
      stub_request(:get, api("person/list.json")).with(query: hash_including({}))
                                                 .to_return(json("data" => [], "total" => 0))

      assert_nil CashCtrl::Person.where(city: "Atlantis").delete_all
      assert_not_requested :post, api("person/delete.json")
    end
  end

  describe "update" do
    it "takes the id as the first argument" do
      stub_read(5)
      stub = stub_request(:post, api("person/update.json"))
             .with(body: hash_including("id" => "5", "firstName" => "Ada"))
             .to_return(json("success" => true))

      CashCtrl::Person.update(5, first_name: "Ada")

      assert_requested stub
    end
  end

  describe "tree" do
    it "returns typed nodes with children" do
      stub = stub_request(:get, api("person/category/tree.json"))
             .with(query: { "id" => "4", "lang" => "en" })
             .to_return(json("data" => [{
               "id" => 4,
               "name" => "Customers",
               "children" => [{ "id" => 7, "name" => "Retail", "children" => [{ "id" => 9, "name" => "Online" }] }],
             }]
                            )
                       )

      tree = CashCtrl::Person::Category.tree(4)

      assert_requested stub
      assert_instance_of CashCtrl::Collection, tree
      node = tree.first
      assert_instance_of CashCtrl::Models::Category, node
      assert_equal "Retail", node.children.first.name
      assert_equal 9, node.children.first.children.first.id
      assert_instance_of CashCtrl::Resources::Person::Category, node.children.first.resource
    end
  end
end
