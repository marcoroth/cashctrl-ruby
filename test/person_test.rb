# frozen_string_literal: true

require "test_helper"

class PersonTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  describe "Person" do
    it "lists persons" do
      stub_cashctrl_request(:get, "person/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "firstName" => "John", "lastName" => "Doe", "isCustomer" => true },
            { "id" => 2, "firstName" => "Jane", "lastName" => "Smith", "isCustomer" => false },
          ],
          "total" => 2,
        }
      )

      persons = CashCtrl::Person.list

      assert_equal 2, persons.count
      assert_instance_of CashCtrl::Models::Person, persons.first
      assert_equal "John", persons.first.first_name
      assert_equal "Doe", persons.first.last_name
    end

    it "creates person" do
      stub_cashctrl_request(:post, "person/create.json",
        response_body: { "success" => true, "insertId" => 123 }
      )
      stub_cashctrl_request(:get, "person/read.json", response_body: { "success" => true, "data" => { "id" => 123 } })

      result = CashCtrl::Person.create(firstName: "New", lastName: "Person", isCustomer: true)

      assert_predicate result, :persisted?
      assert_equal 123, result.id
    end

    it "categorizes persons" do
      stub_cashctrl_request(:post, "person/categorize.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::Person.categorize(ids: [1, 2], target: 5)

      assert result["success"]
    end

    it "exports to VCF format" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/person/list\.vcf}).to_return(
        status: 200, body: "BEGIN:VCARD\nVERSION:3.0\nEND:VCARD", headers: {}
      )

      vcf = CashCtrl::Person.list_vcf

      assert_includes vcf, "BEGIN:VCARD"
    end
  end

  describe "Person::Category" do
    it "lists person categories" do
      stub_cashctrl_request(:get, "person/category/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "name" => "Customers" },
            { "id" => 2, "name" => "Suppliers" },
          ],
          "total" => 2,
        }
      )

      categories = CashCtrl::Person::Category.list

      assert_equal 2, categories.count
    end
  end

  describe "Person::Title" do
    it "lists titles" do
      stub_cashctrl_request(:get, "person/title/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "name" => "Mr." },
            { "id" => 2, "name" => "Mrs." },
          ],
          "total" => 2,
        }
      )

      titles = CashCtrl::Person::Title.list

      assert_equal 2, titles.count
    end
  end
end
