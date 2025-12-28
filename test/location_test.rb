# frozen_string_literal: true

require "test_helper"

class LocationTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    Cashctrl.reset!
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

      locations = Cashctrl::Location.list

      assert_equal 2, locations.count
      assert_instance_of Cashctrl::Models::Location, locations.first
      assert_equal "Main Office", locations.first.name
    end

    it "reads single location" do
      stub_cashctrl_request(:get, "location/read.json",
        response_body: {
          "data" => { "id" => 1, "name" => "Main Office", "address" => "123 Main St" },
        }
      )

      location = Cashctrl::Location.read(id: 1)

      assert_instance_of Cashctrl::Models::Location, location
      assert_equal "Main Office", location.name
    end

    it "creates location" do
      stub_cashctrl_request(:post, "location/create.json",
        response_body: { "success" => true, "insertId" => 3 }
      )

      result = Cashctrl::Location.create(name: "New Office", address: "789 New St")

      assert result["success"]
      assert_equal 3, result["insertId"]
    end

    it "updates location" do
      stub_cashctrl_request(:post, "location/update.json",
        response_body: { "success" => true }
      )

      result = Cashctrl::Location.update(id: 1, name: "Updated Office")

      assert result["success"]
    end

    it "deletes locations" do
      stub_cashctrl_request(:post, "location/delete.json",
        response_body: { "success" => true }
      )

      result = Cashctrl::Location.delete(ids: [1])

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

      assert_equal "First", Cashctrl::Location.first.name

      stub_cashctrl_request(:get, "location/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "name" => "First" },
            { "id" => 2, "name" => "Last" },
          ],
          "total" => 2,
        }
      )

      assert_equal "Last", Cashctrl::Location.last.name
    end
  end
end
