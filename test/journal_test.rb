# frozen_string_literal: true

require "test_helper"

class JournalTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  describe "Journal.create with account resolution" do
    it "accepts integer account IDs" do
      stub_cashctrl_request(:post, "journal/create.json", response_body: { "success" => true, "insertId" => 1 })

      result = CashCtrl::Journal.create(
        debitId: 1,
        creditId: 2,
        amount: 100.00,
        dateAdded: "2024-01-15",
        title: "Test entry"
      )

      assert result["success"]
    end

    it "accepts account numbers as strings" do
      stub_cashctrl_request(:get, "account/list.json",
        response_body: {
          "data" => [
            { "id" => 10, "number" => "1000", "name" => "Cash" },
            { "id" => 20, "number" => "2000", "name" => "Bank" },
          ],
          "total" => 2,
        }
      )

      stub_cashctrl_request(:post, "journal/create.json", response_body: { "success" => true, "insertId" => 1 })

      result = CashCtrl::Journal.create(
        debit: "1000",
        credit: "2000",
        amount: 100.00,
        dateAdded: "2024-01-15",
        title: "Test entry"
      )

      assert result["success"]
    end

    it "accepts Account model objects" do
      stub_cashctrl_request(:post, "journal/create.json", response_body: { "success" => true, "insertId" => 1 })

      debit_account = CashCtrl::Models::Account.new({ "id" => 10, "number" => "1000" })
      credit_account = CashCtrl::Models::Account.new({ "id" => 20, "number" => "2000" })

      result = CashCtrl::Journal.create(
        debit: debit_account,
        credit: credit_account,
        amount: 100.00,
        dateAdded: "2024-01-15",
        title: "Test entry"
      )

      assert result["success"]
    end

    it "raises ArgumentError for invalid account type" do
      assert_raises(ArgumentError) do
        CashCtrl::Journal.create(
          debit: 1.5, # Float is invalid
          credit: 2,
          amount: 100.00
        )
      end
    end

    it "raises ArgumentError when account number not found" do
      stub_cashctrl_request(:get, "account/list.json",
        response_body: {
          "data" => [{ "id" => 1, "number" => "1000" }],
          "total" => 1,
        }
      )

      assert_raises(ArgumentError) do
        CashCtrl::Journal.create(
          debit: "9999", # Non-existent account
          credit: "1000",
          amount: 100.00
        )
      end
    end
  end
end
