# frozen_string_literal: true

require "test_helper"

class CollectionTest < Minitest::Spec
  describe "Collection" do
    it "creates collection from API response" do
      response = {
        "data" => [
          { "id" => 1, "name" => "First" },
          { "id" => 2, "name" => "Second" },
        ],
        "total" => 2,
      }

      collection = Cashctrl::Collection.from_response(response)

      assert_equal 2, collection.count
      assert_equal 2, collection.total
    end

    it "converts items to resource class" do
      response = {
        "data" => [
          { "id" => 1, "number" => "1000", "name" => "Cash" },
          { "id" => 2, "number" => "1100", "name" => "Bank" },
        ],
        "total" => 2,
      }

      collection = Cashctrl::Collection.from_response(response, resource_class: Cashctrl::Models::Account)

      assert_instance_of Cashctrl::Models::Account, collection.first
      assert_equal 1, collection.first.id
      assert_equal "1000", collection.first.number
    end

    it "is enumerable" do
      response = {
        "data" => [
          { "id" => 1, "name" => "First" },
          { "id" => 2, "name" => "Second" },
          { "id" => 3, "name" => "Third" },
        ],
        "total" => 3,
      }

      collection = Cashctrl::Collection.from_response(response)

      assert_equal [1, 2, 3], collection.map(&:id)
      assert_equal 3, collection.count
      assert(collection.any? { |item| item.id == 2 })
    end

    it "supports first and last" do
      response = {
        "data" => [
          { "id" => 1, "name" => "First" },
          { "id" => 2, "name" => "Second" },
          { "id" => 3, "name" => "Third" },
        ],
        "total" => 3,
      }

      collection = Cashctrl::Collection.from_response(response)

      assert_equal 1, collection.first.id
      assert_equal 3, collection.last.id
    end

    it "handles empty response" do
      response = {
        "data" => [],
        "total" => 0,
      }

      collection = Cashctrl::Collection.from_response(response)

      assert_equal 0, collection.count
      assert_equal 0, collection.total
      assert_nil collection.first
    end

    it "handles response without data key" do
      response = [
        { "id" => 1, "name" => "First" },
      ]

      collection = Cashctrl::Collection.from_response(response)

      assert_equal 1, collection.count
    end
  end
end
