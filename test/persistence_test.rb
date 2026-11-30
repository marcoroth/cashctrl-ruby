# frozen_string_literal: true

require "test_helper"

class PersistenceTest < Minitest::Spec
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

  def person_data(overrides = {})
    {
      "id" => 5, "firstName" => "Ada", "lastName" => "Lovelace", "categoryId" => 3, "isInactive" => false,
      "created" => "2024-01-01 10:00:00", "createdBy" => "admin"
    }.merge(overrides)
  end

  def stub_person_read(data = person_data)
    stub_request(:get, api("person/read.json")).with(query: hash_including("id" => "5"))
                                               .to_return(json("success" => true, "data" => data))
  end

  describe "new records" do
    it "builds an unsaved record from snake_case attributes" do
      person = CashCtrl::Person.new(first_name: "Ada", last_name: "Lovelace")

      assert_instance_of CashCtrl::Models::Person, person
      assert_equal "Ada", person.first_name
      assert_predicate person, :new_record?
      refute_predicate person, :persisted?
    end

    it "creates the record on save and takes the id from insertId" do
      stub = stub_request(:post, api("person/create.json"))
             .with(body: { "firstName" => "Ada", "lastName" => "Lovelace", "categoryId" => "3", "lang" => "en" })
             .to_return(json("success" => true, "insertId" => 42, "message" => "Person saved"))

      person = CashCtrl::Person.new(first_name: "Ada", last_name: "Lovelace", category_id: 3)

      assert person.save
      assert_requested stub
      assert_equal 42, person.id
      assert_predicate person, :persisted?
      refute_predicate person, :changed?
      assert_equal "Person saved", person.response["message"]
    end

    it "serializes dates and decimals" do
      stub = stub_request(:post, api("journal/create.json"))
             .with(body: hash_including("dateAdded" => "2024-01-15", "amount" => "100.5", "debitId" => "1"))
             .to_return(json("success" => true, "insertId" => 7))

      journal = CashCtrl::Journal.new(date_added: "2024-01-15", amount: "100.50", debit_id: 1)

      assert_instance_of Date, journal.date_added
      assert journal.save
      assert_requested stub
    end

    it "resolves debit and credit accounts when building journal entries" do
      stub_request(:get, api("account/list.json")).with(query: hash_including({})).to_return(
        json("data" => [{ "id" => 3, "number" => "1020" }, { "id" => 22, "number" => "6500" }], "total" => 2)
      )
      stub = stub_request(:post, api("journal/create.json"))
             .with(body: hash_including("debitId" => "22", "creditId" => "3", "amount" => "42.5"))
             .to_return(json("success" => true, "insertId" => 6))

      journal = CashCtrl::Journal.new(debit: "6500", credit: "1020", amount: 42.5, date_added: "2028-01-15")

      assert journal.save
      assert_requested stub
      assert_equal 22, journal.debit_id
    end

    it "builds records bound to an explicit client" do
      client = CashCtrl::Client.new(org: "otherorg", api_key: "otherkey")
      stub = stub_request(:post, "https://otherorg.cashctrl.com/api/v1/person/create.json")
             .with(body: hash_including("firstName" => "Ada"))
             .to_return(json("success" => true, "insertId" => 1))

      assert client.people.build(first_name: "Ada").save
      assert_requested stub
    end
  end

  describe "loaded records" do
    it "keeps track of the resource and client that loaded them" do
      stub_person_read
      client = CashCtrl::Client.new(org: "testorg", api_key: "testkey")

      person = client.people.find(5)

      assert_equal client, person.resource.client
      assert_instance_of CashCtrl::Resources::Person, person.resource
    end

    it "binds records loaded from list" do
      stub_request(:get, api("person/list.json")).with(query: hash_including({})).to_return(json("data" => [person_data], "total" => 1))

      assert_instance_of CashCtrl::Resources::Person, CashCtrl::Person.list.first.resource
    end

    it "sends id and all writable attributes on save" do
      stub_person_read
      stub = stub_request(:post, api("person/update.json"))
             .with(body: {
               "id" => "5", "firstName" => "Grace", "lastName" => "Lovelace", "categoryId" => "3",
               "isInactive" => "false", "lang" => "en"
             }
                  )
             .to_return(json("success" => true, "message" => "Person saved"))

      person = CashCtrl::Person.find(5)
      person.first_name = "Grace"

      assert person.save
      assert_requested stub
      assert_equal({ "first_name" => ["Ada", "Grace"] }, person.saved_changes)
    end

    it "updates attributes and saves" do
      stub_person_read
      stub = stub_request(:post, api("person/update.json"))
             .with(body: hash_including("id" => "5", "lastName" => "Hopper"))
             .to_return(json("success" => true))

      person = CashCtrl::Person.find(5)

      assert person.update(last_name: "Hopper")
      assert_requested stub
      assert_equal "Hopper", person.last_name
    end

    it "destroys the record" do
      stub_person_read
      stub = stub_request(:post, api("person/delete.json"))
             .with(body: { "ids" => "5", "lang" => "en" })
             .to_return(json("success" => true))

      person = CashCtrl::Person.find(5)

      assert_equal person, person.destroy
      assert_requested stub
      assert_predicate person, :destroyed?
      refute_predicate person, :persisted?
    end

    it "reloads the record and discards changes" do
      stub_person_read
      person = CashCtrl::Person.find(5)
      person.first_name = "Grace"

      stub_person_read(person_data("lastName" => "Byron"))

      assert_equal person, person.reload
      assert_equal "Ada", person.first_name
      assert_equal "Byron", person.last_name
      refute_predicate person, :changed?
    end
  end

  describe "dirty tracking" do
    it "tracks changes to attributes" do
      person = CashCtrl::Models::Person.new(person_data)
      person.first_name = "Grace"
      person.notes = "Admiral"

      assert_predicate person, :changed?
      assert_equal ["first_name", "notes"], person.changed
      assert_equal({ "first_name" => ["Ada", "Grace"], "notes" => [nil, "Admiral"] }, person.changes)
      assert_predicate person, :first_name_changed?
      refute_predicate person, :last_name_changed?
      assert_equal "Ada", person.first_name_was
    end

    it "forgets changes that are reverted" do
      person = CashCtrl::Models::Person.new(person_data)
      person.first_name = "Grace"
      person.first_name = "Ada"

      refute_predicate person, :changed?
    end

    it "does not track assignments of the same value" do
      person = CashCtrl::Models::Person.new(person_data)
      person.category_id = "3"

      refute_predicate person, :changed?
    end

    it "assigns attributes in bulk" do
      person = CashCtrl::Models::Person.new(person_data)
      person.assign_attributes(first_name: "Grace", "lastName" => "Hopper")
      person.attributes = { notes: "Admiral" }

      assert_equal "Grace", person.first_name
      assert_equal "Hopper", person.last_name
      assert_equal "Admiral", person.notes
    end

    it "returns snake_case attributes" do
      person = CashCtrl::Models::Person.new(person_data)

      assert_equal "Ada", person.attributes["first_name"]
      assert_equal false, person.attributes["is_inactive"]
      assert_equal 3, person.attributes["category_id"]
    end
  end

  describe "errors" do
    def stub_invalid_create
      stub_request(:post, api("person/create.json")).to_return(
        json(
          "success" => false,
          "errors" => [
            { "field" => "firstName", "message" => "This field cannot be empty." },
            { "field" => "lastName", "message" => "This field cannot be empty." },
          ]
        )
      )
    end

    it "returns false from save and fills errors" do
      stub_invalid_create
      person = CashCtrl::Person.new

      refute person.save
      assert_equal ["This field cannot be empty."], person.errors[:first_name]
      assert_includes person.errors.full_messages, "First name This field cannot be empty."
      assert_equal 2, person.errors.count
      assert_predicate person, :new_record?
    end

    it "raises from save! with the record and errors" do
      stub_invalid_create
      person = CashCtrl::Person.new

      error = assert_raises(CashCtrl::ValidationError) { person.save! }

      assert_equal person, error.record
      assert_equal "firstName", error.errors.first["field"]
      assert person.errors.include?(:last_name)
    end

    it "puts messages without a field on base" do
      stub_request(:post, api("person/create.json")).to_return(json("success" => false, "message" => "Nope"))
      person = CashCtrl::Person.new

      refute person.save
      assert_equal ["Nope"], person.errors[:base]
      assert_equal ["Nope"], person.errors.full_messages
    end

    it "uses errorMessage when CashCtrl sends no message" do
      stub_request(:post, api("person/create.json")).to_return(
        json("success" => false, "errorMessage" => "This person does not exist.", "data" => nil)
      )
      person = CashCtrl::Person.new

      error = assert_raises(CashCtrl::ValidationError) { person.save! }

      assert_equal "This person does not exist.", error.message
      assert_equal ["This person does not exist."], person.errors[:base]
    end

    it "clears errors on the next save" do
      stub_invalid_create
      person = CashCtrl::Person.new
      person.save

      stub_request(:post, api("person/create.json")).to_return(json("success" => true, "insertId" => 1))

      assert person.save
      assert_empty person.errors
    end

    it "raises when a record has no resource" do
      assert_raises(CashCtrl::Error) { CashCtrl::Models::Person.new.save }
    end
  end

  describe "attachments" do
    it "uploads files and adds them to the existing attachments" do
      stub_request(:get, api("journal/read.json")).with(query: hash_including("id" => "9")).to_return(
        json("success" => true, "data" => { "id" => 9, "attachments" => [{ "fileId" => 3 }] })
      )
      stub_request(:post, api("file/prepare.json"))
        .to_return(json("success" => true, "data" => [{ "fileId" => 42, "writeUrl" => "https://storage.example.com/w" }]))
      stub_request(:put, "https://storage.example.com/w").with(body: "%PDF-1.4").to_return(status: 200)
      stub_request(:post, api("file/persist.json")).with(body: hash_including("ids" => "42"))
                                                   .to_return(json("success" => true))
      update = stub_request(:post, api("journal/update_attachments.json"))
               .with(body: { "id" => "9", "fileIds" => "3,42,8", "lang" => "en" })
               .to_return(json("success" => true))

      journal = CashCtrl::Journal.find(9)
      journal.attach(StringIO.new("%PDF-1.4"), 8)

      assert_requested update
    end

    it "is available on every resource with attachments" do
      [
        CashCtrl::Account, CashCtrl::Account::Bank, CashCtrl::Account::CostCenter, CashCtrl::Inventory::Article,
        CashCtrl::Inventory::Asset, CashCtrl::Journal, CashCtrl::Order, CashCtrl::Person, CashCtrl::Salary::Statement
      ].each do |resource|
        assert_includes resource.ancestors, CashCtrl::Resources::Attachments
      end
    end

    it "raises on records without attachments" do
      currency = CashCtrl::Currency.new(code: "EUR")

      assert_raises(CashCtrl::Error) { currency.attach(1) }
    end
  end

  describe "equality" do
    it "does not treat different new records as equal" do
      refute_equal CashCtrl::Person.new, CashCtrl::Person.new
    end
  end
end
