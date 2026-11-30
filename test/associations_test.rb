# frozen_string_literal: true

require "test_helper"

class AssociationsTest < Minitest::Spec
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

  def stub_read(path, data, org: "testorg")
    stub_request(:get, api("#{path}/read.json", org: org))
      .with(query: { "id" => data["id"].to_s, "lang" => "en" })
      .to_return(json("success" => true, "data" => data))
  end

  let(:journal_data) do
    {
      "id" => 9,
      "debitId" => 22,
      "creditId" => 3,
      "associateId" => nil,
      "taxId" => 0,
      "amount" => 42.5,
      "attachments" => [{ "id" => 5, "fileId" => 4, "name" => "ar-test.pdf", "mimeType" => "application/pdf" }],
    }
  end

  describe "belongs_to" do
    it "loads the associated record once" do
      stub_read("journal", journal_data)
      read = stub_read("account", { "id" => 22, "number" => "6500", "name" => "Administrative expenses" })

      journal = CashCtrl::Journal.find(9)

      assert_instance_of CashCtrl::Models::Account, journal.debit
      assert_equal "6500", journal.debit.number
      assert_requested read, times: 1
      assert_instance_of CashCtrl::Resources::Account, journal.debit.resource
    end

    it "returns nil for empty foreign keys" do
      stub_read("journal", journal_data)

      journal = CashCtrl::Journal.find(9)

      assert_nil journal.associate
      assert_nil journal.tax
    end

    it "returns nil when the associated record does not exist" do
      stub_read("journal", journal_data)
      stub_request(:get, api("account/read.json")).with(query: hash_including("id" => "3"))
                                                  .to_return(json("success" => false, "errorMessage" => "Nope", "data" => nil))

      assert_nil CashCtrl::Journal.find(9).credit
    end

    it "binds categories to the resource of their record" do
      stub_read("person", { "id" => 7, "categoryId" => 2 })
      read = stub_read("person/category", { "id" => 2, "name" => "Customers" })

      category = CashCtrl::Person.find(7).category

      assert_requested read
      assert_instance_of CashCtrl::Resources::Person::Category, category.resource
      assert_equal "Customers", category.name
    end

    it "uses the client that loaded the record" do
      client = CashCtrl::Client.new(org: "otherorg", api_key: "otherkey")
      stub_read("order", { "id" => 3, "associateId" => 7 }, org: "otherorg")
      read = stub_read("person", { "id" => 7, "firstName" => "Ada" }, org: "otherorg")

      assert_equal "Ada", client.orders.find(3).associate.first_name
      assert_requested read
    end

    it "loads again after the foreign key changes and after reload" do
      stub_read("journal", journal_data)
      first = stub_read("account", { "id" => 22, "number" => "6500" })
      second = stub_read("account", { "id" => 3, "number" => "1020" })

      journal = CashCtrl::Journal.find(9)
      journal.debit
      journal.debit_id = 3

      assert_equal "1020", journal.debit.number

      journal.reload
      journal.debit

      assert_requested first, times: 2
      assert_requested second, times: 1
    end
  end

  describe "assigning records" do
    it "sets the foreign key from a record" do
      account = CashCtrl::Models::Account.new({ "id" => 22, "number" => "6500" })
      journal = CashCtrl::Models::Journal.new({ "id" => 9, "debitId" => 1 })

      journal.debit = account

      assert_equal 22, journal.debit_id
      assert_equal({ "debit_id" => [1, 22] }, journal.changes)
      assert_same account, journal.debit
    end

    it "accepts records and ids in assign_attributes" do
      ada = CashCtrl::Models::Person.new({ "id" => 7 })
      order = CashCtrl::Models::Order.new({ "id" => 3 })

      order.assign_attributes(associate: ada, currency: 2)

      assert_equal 7, order.associate_id
      assert_equal 2, order.currency_id
    end

    it "accepts records when building and creating" do
      ada = CashCtrl::Models::Person.new({ "id" => 7 })
      category = CashCtrl::Models::Category.new({ "id" => 4 })
      create = stub_request(:post, api("order/create.json"))
               .with(body: hash_including("associateId" => "7", "categoryId" => "4"))
               .to_return(json("success" => true, "insertId" => 3))
      stub_read("order", { "id" => 3, "associateId" => 7, "categoryId" => 4 })

      order = CashCtrl::Order.create(associate: ada, category: category, date: "2028-01-15")

      assert_requested create
      assert_equal 7, order.associate_id
    end
  end

  describe "where" do
    it "turns records into foreign key filters" do
      ada = CashCtrl::Models::Person.new({ "id" => 7 })
      stub = stub_request(:get, api("order/list.json"))
             .with(query: hash_including(
               "filter" => [{ comparison: "eq", field: "associateId", value: 7 }].to_json
             )
                  )
             .to_return(json("data" => [], "total" => 0))

      CashCtrl::Order.where(associate: ada).to_a

      assert_requested stub
    end

    it "passes category records as the category list parameter" do
      category = CashCtrl::Models::Category.new({ "id" => 2 })
      stub = stub_request(:get, api("person/list.json"))
             .with(query: hash_including("categoryId" => "2"))
             .to_return(json("data" => [], "total" => 0))

      CashCtrl::Person.where(category: category).to_a

      assert_requested stub
    end
  end

  describe "nested records" do
    let(:items) do
      [
        { "id" => 11, "accountId" => 3, "debit" => 100, "credit" => nil, "description" => "debit", "taxId" => nil },
        { "id" => 10, "accountId" => 42, "debit" => nil, "credit" => 60, "description" => "credit 60" },
      ]
    end

    it "types journal items and loads their accounts" do
      stub_read("journal", { "id" => 10, "items" => items })
      stub_read("account", { "id" => 42, "number" => "3200" })

      journal = CashCtrl::Journal.find(10)
      item = journal.items.last

      assert_instance_of CashCtrl::Models::JournalItem, item
      assert_equal BigDecimal("60"), item.credit
      assert_equal "3200", item.account.number
      assert_nil item.tax
      assert_same item, journal.items.last
    end

    it "types order items" do
      stub_read("order", { "id" => 3, "items" => [{ "name" => "AR Test item", "quantity" => 2, "unitPrice" => 50, "accountId" => 42, "unitId" => 1 }] })
      stub_read("inventory/unit", { "id" => 1, "name" => "pcs" })

      item = CashCtrl::Order.find(3).items.first

      assert_instance_of CashCtrl::Models::OrderItem, item
      assert_equal BigDecimal("50"), item.unit_price
      assert_equal "pcs", item.unit.name
    end

    it "types attachments and loads their files" do
      stub_read("journal", journal_data)
      read = stub_read("file", { "id" => 4, "name" => "ar-test.pdf" })

      attachment = CashCtrl::Journal.find(9).attachments.first

      assert_instance_of CashCtrl::Models::Attachment, attachment
      assert_equal "application/pdf", attachment.mime_type
      assert_equal "ar-test.pdf", attachment.file.name
      assert_requested read
    end

    it "uses the client of the parent record" do
      client = CashCtrl::Client.new(org: "otherorg", api_key: "otherkey")
      stub_read("journal", { "id" => 10, "items" => items }, org: "otherorg")
      read = stub_read("account", { "id" => 3, "number" => "1020" }, org: "otherorg")

      assert_equal "1020", client.journals.find(10).items.first.account.number
      assert_requested read
    end

    it "sends items assigned as records" do
      item = CashCtrl::Models::JournalItem.new({ "accountId" => 3, "debit" => 10 })
      create = stub_request(:post, api("journal/create.json"))
               .with(body: hash_including("items" => [item.to_h].to_json))
               .to_return(json("success" => true))

      CashCtrl::Journal.new(date_added: "2028-01-15", items: [item]).save

      assert_requested create
    end

    it "returns an empty list without items" do
      assert_empty CashCtrl::Models::Journal.new({ "id" => 1 }).items
      assert_empty CashCtrl::Models::Journal.new({ "id" => 1 }).attachments
    end
  end

  it "declares associations for foreign keys that exist" do
    CashCtrl::Models.constants.map { |name| CashCtrl::Models.const_get(name) }.each do |model|
      model.associations.each do |name, options|
        assert model.attributes.key?(options[:foreign_key]), "#{model}##{name} has no #{options[:foreign_key]}"
        assert CashCtrl::Resources.const_get(options[:resource]) < CashCtrl::Resources::Base
      end
    end
  end
end
