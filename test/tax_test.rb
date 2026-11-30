# frozen_string_literal: true

require "test_helper"

class TaxTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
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

      taxes = CashCtrl::Tax.list

      assert_equal 2, taxes.count
      assert_instance_of CashCtrl::Models::Tax, taxes.first
      assert_equal "VAT 8.1%", taxes.first.name
    end

    it "reads single tax rate" do
      stub_cashctrl_request(:get, "tax/read.json",
        response_body: {
          "data" => { "id" => 1, "name" => "VAT 8.1%", "percentage" => "8.1" },
        }
      )

      tax = CashCtrl::Tax.read(id: 1)

      assert_instance_of CashCtrl::Models::Tax, tax
      assert_equal "VAT 8.1%", tax.name
    end

    it "creates tax rate" do
      stub_cashctrl_request(:post, "tax/create.json",
        response_body: { "success" => true, "insertId" => 10 }
      )
      stub_cashctrl_request(:get, "tax/read.json", response_body: { "success" => true, "data" => { "id" => 10 } })

      result = CashCtrl::Tax.create(name: "Custom Tax", percentage: 5.0)

      assert_predicate result, :persisted?
      assert_equal 10, result.id
    end

    it "updates tax rate" do
      stub_cashctrl_request(:get, "tax/read.json", response_body: { "success" => true, "data" => { "id" => 1, "name" => "VAT", "percentage" => "8.1" } })
      update = stub_request(:post, "https://testorg.cashctrl.com/api/v1/tax/update.json")
               .with(body: hash_including({ "id" => "1", "percentage" => "8.2" }))
               .to_return(status: 200, body: { "success" => true }.to_json, headers: { "Content-Type" => "application/json" })

      result = CashCtrl::Tax.update(id: 1, percentage: 8.2)

      assert_instance_of CashCtrl::Models::Tax, result
      assert_requested update
    end

    it "deletes tax rates" do
      stub_cashctrl_request(:post, "tax/delete.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::Tax.delete(ids: [1, 2])

      assert result["success"]
    end

    it "supports all alias" do
      stub_cashctrl_request(:get, "tax/list.json",
        response_body: {
          "data" => [{ "id" => 1, "name" => "VAT" }],
          "total" => 1,
        }
      )

      taxes = CashCtrl::Tax.all

      assert_equal 1, taxes.count
    end

    it "supports find alias" do
      stub_cashctrl_request(:get, "tax/read.json",
        response_body: {
          "data" => { "id" => 1, "name" => "VAT 8.1%" },
        }
      )

      tax = CashCtrl::Tax.find(1)

      assert_equal 1, tax.id
    end
  end
end
