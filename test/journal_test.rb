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
      stub_cashctrl_request(:get, "journal/read.json", response_body: { "success" => true, "data" => { "id" => 1 } })

      result = CashCtrl::Journal.create(
        debitId: 1,
        creditId: 2,
        amount: 100.00,
        dateAdded: "2024-01-15",
        title: "Test entry"
      )

      assert_predicate result, :persisted?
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
      stub_cashctrl_request(:get, "journal/read.json", response_body: { "success" => true, "data" => { "id" => 1 } })

      result = CashCtrl::Journal.create(
        debit: "1000",
        credit: "2000",
        amount: 100.00,
        dateAdded: "2024-01-15",
        title: "Test entry"
      )

      assert_predicate result, :persisted?
    end

    it "accepts Account model objects" do
      stub_cashctrl_request(:post, "journal/create.json", response_body: { "success" => true, "insertId" => 1 })
      stub_cashctrl_request(:get, "journal/read.json", response_body: { "success" => true, "data" => { "id" => 1 } })

      debit_account = CashCtrl::Models::Account.new({ "id" => 10, "number" => "1000" })
      credit_account = CashCtrl::Models::Account.new({ "id" => 20, "number" => "2000" })

      result = CashCtrl::Journal.create(
        debit: debit_account,
        credit: credit_account,
        amount: 100.00,
        dateAdded: "2024-01-15",
        title: "Test entry"
      )

      assert_predicate result, :persisted?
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

  describe "Journal.add_attachments" do
    it "keeps existing attachments and adds new ones" do
      stub_cashctrl_request(:get, "journal/read.json",
        response_body: {
          "success" => true,
          "data" => {
            "id" => 4,
            "attachments" => [{ "id" => 1, "fileId" => 1, "journalId" => 4, "name" => "a.pdf" }],
          },
        }
      )
      stub = stub_request(:post, "https://testorg.cashctrl.com/api/v1/journal/update_attachments.json")
             .with(body: hash_including("id" => "4", "fileIds" => "1,2"))
             .to_return(
               status: 200,
               body: { "success" => true }.to_json,
               headers: { "Content-Type" => "application/json" }
             )

      CashCtrl::Journal.add_attachments(id: 4, file_ids: [2, 1])

      assert_requested stub
    end

    it "works when the entry has no attachments yet" do
      stub_cashctrl_request(:get, "journal/read.json",
        response_body: { "success" => true, "data" => { "id" => 5, "attachments" => [] } }
      )
      stub = stub_request(:post, "https://testorg.cashctrl.com/api/v1/journal/update_attachments.json")
             .with(body: hash_including("id" => "5", "fileIds" => "3"))
             .to_return(
               status: 200,
               body: { "success" => true }.to_json,
               headers: { "Content-Type" => "application/json" }
             )

      CashCtrl::Journal.add_attachments(id: 5, file_ids: 3)

      assert_requested stub
    end
  end
end
