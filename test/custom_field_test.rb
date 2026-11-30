# frozen_string_literal: true

require "test_helper"

class CustomFieldTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  describe "CustomField" do
    it "lists custom fields" do
      stub_cashctrl_request(:get, "customfield/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "name" => "Project Code", "type" => "TEXT" },
            { "id" => 2, "name" => "Priority", "type" => "COMBOBOX" },
          ],
          "total" => 2,
        }
      )

      fields = CashCtrl::CustomField.list

      assert_equal 2, fields.count
      assert_instance_of CashCtrl::Models::CustomField, fields.first
      assert_equal "Project Code", fields.first.name
    end

    it "reads single custom field" do
      stub_cashctrl_request(:get, "customfield/read.json",
        response_body: {
          "data" => { "id" => 1, "name" => "Project Code", "type" => "TEXT" },
        }
      )

      field = CashCtrl::CustomField.read(id: 1)

      assert_instance_of CashCtrl::Models::CustomField, field
      assert_equal "Project Code", field.name
    end

    it "gets available types" do
      stub_cashctrl_request(:get, "customfield/types.json",
        response_body: {
          "data" => ["TEXT", "NUMBER", "DATE", "COMBOBOX", "CHECKBOX"],
        }
      )

      types = CashCtrl::CustomField.types

      assert_includes types["data"], "TEXT"
      assert_includes types["data"], "COMBOBOX"
    end

    it "creates custom field" do
      stub_cashctrl_request(:post, "customfield/create.json",
        response_body: { "success" => true, "insertId" => 10 }
      )
      stub_cashctrl_request(:get, "customfield/read.json", response_body: { "success" => true, "data" => { "id" => 10 } })

      result = CashCtrl::CustomField.create(name: "New Field", type: "TEXT")

      assert_predicate result, :persisted?
    end

    it "updates custom field" do
      stub_cashctrl_request(:get, "customfield/read.json", response_body: { "success" => true, "data" => { "id" => 1, "name" => "Field" } })
      update = stub_request(:post, "https://testorg.cashctrl.com/api/v1/customfield/update.json")
               .with(body: hash_including({ "id" => "1", "name" => "Updated Field" }))
               .to_return(status: 200, body: { "success" => true }.to_json, headers: { "Content-Type" => "application/json" })

      result = CashCtrl::CustomField.update(id: 1, name: "Updated Field")

      assert_instance_of CashCtrl::Models::CustomField, result
      assert_requested update
    end

    it "reorders custom fields" do
      stub_cashctrl_request(:post, "customfield/reorder.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::CustomField.reorder(ids: [3, 1], target: 2)

      assert result["success"]
    end

    it "deletes custom fields" do
      stub_cashctrl_request(:post, "customfield/delete.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::CustomField.delete(ids: [1])

      assert result["success"]
    end
  end
end
