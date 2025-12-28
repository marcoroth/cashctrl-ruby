# frozen_string_literal: true

require "test_helper"

class ResourceTest < Minitest::Spec
  describe "Resource" do
    it "creates resource from hash" do
      data = { "id" => 1, "name" => "Test" }
      resource = Cashctrl::Resource.new(data)

      assert_equal 1, resource.id
      assert_equal "Test", resource.name
    end

    it "provides raw_data access" do
      data = { "id" => 1, "customField" => "value" }
      resource = Cashctrl::Resource.new(data)

      assert_equal data, resource.raw_data
    end

    it "converts camelCase to snake_case" do
      data = { "firstName" => "John", "lastName" => "Doe", "isActive" => true }
      resource = Cashctrl::Resource.new(data)

      assert_equal "John", resource.first_name
      assert_equal "Doe", resource.last_name
      assert_equal true, resource.is_active
    end

    it "coerces datetime fields" do
      data = { "created" => "2024-01-15 10:30:00", "lastUpdated" => "2024-01-16 14:00:00" }
      resource = Cashctrl::Models::Account.new(data)

      assert_instance_of DateTime, resource.created
      assert_instance_of DateTime, resource.last_updated
      assert_equal 2024, resource.created.year
      assert_equal 1, resource.created.month
      assert_equal 15, resource.created.day
    end

    it "coerces decimal fields" do
      data = { "openingAmount" => "1234.56", "endAmount" => 7890.12 }
      resource = Cashctrl::Models::Account.new(data)

      assert_instance_of BigDecimal, resource.opening_amount
      assert_instance_of BigDecimal, resource.end_amount
      assert_equal BigDecimal("1234.56"), resource.opening_amount
    end

    it "coerces boolean fields" do
      data = { "isInactive" => true }
      resource = Cashctrl::Models::Account.new(data)

      assert_equal true, resource.is_inactive
    end

    it "coerces date fields" do
      data = { "dateBirth" => "1990-05-15" }
      resource = Cashctrl::Models::Person.new(data)

      assert_instance_of Date, resource.date_birth
      assert_equal 1990, resource.date_birth.year
      assert_equal 5, resource.date_birth.month
      assert_equal 15, resource.date_birth.day
    end

    it "parses localized strings automatically" do
      data = { "name" => "<values><de>Deutsch</de><en>English</en></values>" }
      resource = Cashctrl::Resource.new(data)

      assert_instance_of Cashctrl::LocalizedString, resource.name
      assert_equal "Deutsch", resource.name.de
      assert_equal "English", resource.name.en
    end

    it "handles nil values" do
      data = { "id" => 1, "name" => nil, "amount" => nil }
      resource = Cashctrl::Resource.new(data)

      assert_equal 1, resource.id
      assert_nil resource.name
      assert_nil resource.amount
    end

    it "returns nil for missing attributes" do
      data = { "id" => 1 }
      resource = Cashctrl::Resource.new(data)

      assert_nil resource.nonexistent_field
    end

    it "creates from API response with data wrapper" do
      response = { "data" => { "id" => 1, "name" => "Test" } }
      resource = Cashctrl::Resource.from_response(response)

      assert_equal 1, resource.id
      assert_equal "Test", resource.name
    end

    it "creates from API response without data wrapper" do
      response = { "id" => 1, "name" => "Test" }
      resource = Cashctrl::Resource.from_response(response)

      assert_equal 1, resource.id
      assert_equal "Test", resource.name
    end
  end
end
