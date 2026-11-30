# frozen_string_literal: true

require "test_helper"

class LocationTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  describe "Location" do
    it "lists locations" do
      stub_cashctrl_request(:get, "location/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "name" => "Main Office", "address" => "123 Main St" },
            { "id" => 2, "name" => "Warehouse", "address" => "456 Storage Ave" },
          ],
          "total" => 2,
        }
      )

      locations = CashCtrl::Location.list

      assert_equal 2, locations.count
      assert_instance_of CashCtrl::Models::Location, locations.first
      assert_equal "Main Office", locations.first.name
    end

    it "reads single location" do
      stub_cashctrl_request(:get, "location/read.json",
        response_body: {
          "data" => { "id" => 1, "name" => "Main Office", "address" => "123 Main St" },
        }
      )

      location = CashCtrl::Location.read(id: 1)

      assert_instance_of CashCtrl::Models::Location, location
      assert_equal "Main Office", location.name
    end

    it "creates location" do
      stub_cashctrl_request(:post, "location/create.json",
        response_body: { "success" => true, "insertId" => 3 }
      )
      stub_cashctrl_request(:get, "location/read.json", response_body: { "success" => true, "data" => { "id" => 3 } })

      result = CashCtrl::Location.create(name: "New Office", address: "789 New St")

      assert_predicate result, :persisted?
      assert_equal 3, result.id
    end

    it "updates location" do
      stub_cashctrl_request(:get, "location/read.json", response_body: { "success" => true, "data" => { "id" => 1, "name" => "Office" } })
      update = stub_request(:post, "https://testorg.cashctrl.com/api/v1/location/update.json")
               .with(body: hash_including({ "id" => "1", "name" => "Updated Office" }))
               .to_return(status: 200, body: { "success" => true }.to_json, headers: { "Content-Type" => "application/json" })

      result = CashCtrl::Location.update(id: 1, name: "Updated Office")

      assert_instance_of CashCtrl::Models::Location, result
      assert_requested update
    end

    it "deletes locations" do
      stub_cashctrl_request(:post, "location/delete.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::Location.delete(ids: [1])

      assert result["success"]
    end

    it "supports first and last" do
      stub_cashctrl_request(:get, "location/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "name" => "First" },
            { "id" => 2, "name" => "Last" },
          ],
          "total" => 2,
        }
      )

      assert_equal "First", CashCtrl::Location.first.name

      stub_cashctrl_request(:get, "location/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "name" => "First" },
            { "id" => 2, "name" => "Last" },
          ],
          "total" => 2,
        }
      )

      assert_equal "Last", CashCtrl::Location.last.name
    end
  end
end
