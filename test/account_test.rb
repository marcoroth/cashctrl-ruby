# frozen_string_literal: true

require "test_helper"

class AccountTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  describe "Account" do
    it "returns balance as BigDecimal" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/account/balance}).to_return(
        status: 200, body: "12345.67", headers: {}
      )

      balance = CashCtrl::Account.balance(id: 1)

      assert_instance_of BigDecimal, balance
      assert_equal BigDecimal("12345.67"), balance
    end

    it "accepts date parameter for balance" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/account/balance}).to_return(
        status: 200, body: "9999.99", headers: {}
      )

      balance = CashCtrl::Account.balance(id: 1, date: "2024-12-31")

      assert_equal BigDecimal("9999.99"), balance
    end

    it "categorizes accounts" do
      stub_cashctrl_request(:post, "account/categorize.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::Account.categorize(ids: [1, 2, 3], target: 5)

      assert result["success"]
    end

    it "updates attachments" do
      stub_cashctrl_request(:post, "account/update_attachments.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::Account.update_attachments(id: 1, file_ids: [10, 20])

      assert result["success"]
    end

    it "finds account by number returning nil when not found" do
      stub_cashctrl_request(:get, "account/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "number" => "1000", "name" => "Cash" },
          ],
          "total" => 1,
        }
      )

      account = CashCtrl::Account.find_by_number("9999")

      assert_nil account
    end
  end

  describe "Account::Category" do
    it "lists categories" do
      stub_cashctrl_request(:get, "account/category/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "name" => "Assets" },
            { "id" => 2, "name" => "Liabilities" },
          ],
          "total" => 2,
        }
      )

      categories = CashCtrl::Account::Category.list

      assert_equal 2, categories.count
    end

    it "gets category tree" do
      stub_cashctrl_request(:get, "account/category/tree.json",
        response_body: {
          "data" => [
            { "id" => 1, "name" => "Assets", "children" => [] },
          ],
        }
      )

      tree = CashCtrl::Account::Category.tree

      assert_equal 1, tree.count
      assert_instance_of CashCtrl::Models::Category, tree.first
      assert_empty tree.first.children
    end

    it "gets the category tree below a parent" do
      stub = stub_request(:get, "https://testorg.cashctrl.com/api/v1/account/category/tree.json")
             .with(query: hash_including("id" => "4"))
             .to_return(
               status: 200,
               body: { "data" => [] }.to_json,
               headers: { "Content-Type" => "application/json" }
             )

      CashCtrl::Account::Category.tree(4)

      assert_requested stub
    end
  end

  describe "Account::CostCenter" do
    it "returns balance as BigDecimal" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/account/costcenter/balance}).to_return(
        status: 200, body: "5000.00", headers: {}
      )

      balance = CashCtrl::Account::CostCenter.balance(id: 1)

      assert_instance_of BigDecimal, balance
      assert_equal BigDecimal("5000.00"), balance
    end
  end
end
