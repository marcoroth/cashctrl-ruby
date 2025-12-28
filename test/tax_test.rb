# frozen_string_literal: true

require "test_helper"

class TaxTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    Cashctrl.reset!
  end

  describe "Tax" do
    it "lists tax rates" do
      stub_cashctrl_request(:get, "tax/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "name" => "VAT 8.1%", "percentage" => "8.1" },
            { "id" => 2, "name" => "VAT 2.6%", "percentage" => "2.6" },
          ],
          "total" => 2,
        }
      )

      taxes = Cashctrl::Tax.list

      assert_equal 2, taxes.count
      assert_instance_of Cashctrl::Models::Tax, taxes.first
      assert_equal "VAT 8.1%", taxes.first.name
    end

    it "reads single tax rate" do
      stub_cashctrl_request(:get, "tax/read.json",
        response_body: {
          "data" => { "id" => 1, "name" => "VAT 8.1%", "percentage" => "8.1" },
        }
      )

      tax = Cashctrl::Tax.read(id: 1)

      assert_instance_of Cashctrl::Models::Tax, tax
      assert_equal "VAT 8.1%", tax.name
    end

    it "creates tax rate" do
      stub_cashctrl_request(:post, "tax/create.json",
        response_body: { "success" => true, "insertId" => 10 }
      )

      result = Cashctrl::Tax.create(name: "Custom Tax", percentage: 5.0)

      assert result["success"]
      assert_equal 10, result["insertId"]
    end

    it "updates tax rate" do
      stub_cashctrl_request(:post, "tax/update.json",
        response_body: { "success" => true }
      )

      result = Cashctrl::Tax.update(id: 1, percentage: 8.2)

      assert result["success"]
    end

    it "deletes tax rates" do
      stub_cashctrl_request(:post, "tax/delete.json",
        response_body: { "success" => true }
      )

      result = Cashctrl::Tax.delete(ids: [1, 2])

      assert result["success"]
    end

    it "supports all alias" do
      stub_cashctrl_request(:get, "tax/list.json",
        response_body: {
          "data" => [{ "id" => 1, "name" => "VAT" }],
          "total" => 1,
        }
      )

      taxes = Cashctrl::Tax.all

      assert_equal 1, taxes.count
    end

    it "supports find alias" do
      stub_cashctrl_request(:get, "tax/read.json",
        response_body: {
          "data" => { "id" => 1, "name" => "VAT 8.1%" },
        }
      )

      tax = Cashctrl::Tax.find(1)

      assert_equal 1, tax.id
    end
  end
end
