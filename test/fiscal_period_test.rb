# frozen_string_literal: true

require "test_helper"

class FiscalPeriodTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  describe "FiscalPeriod" do
    it "lists fiscal periods" do
      stub_cashctrl_request(:get, "fiscalperiod/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "name" => "2024", "start" => "2024-01-01", "end" => "2024-12-31" },
            { "id" => 2, "name" => "2023", "start" => "2023-01-01", "end" => "2023-12-31" },
          ],
          "total" => 2,
        }
      )

      periods = CashCtrl::FiscalPeriod.list

      assert_equal 2, periods.count
      assert_instance_of CashCtrl::Models::FiscalPeriod, periods.first
    end

    it "returns the current fiscal period" do
      stub_cashctrl_request(:get, "fiscalperiod/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "name" => "2024", "start" => "2024-01-01", "end" => "2024-12-31", "isCurrent" => false },
            { "id" => 2, "name" => "2025", "start" => "2025-01-01", "end" => "2025-12-31", "isCurrent" => true },
          ],
          "total" => 2,
        }
      )

      current = CashCtrl::FiscalPeriod.current

      assert_instance_of CashCtrl::Models::FiscalPeriod, current
      assert_equal 2, current.id
      assert_equal "2025", current.name
      assert current.is_current
    end

    it "gets fiscal period result" do
      stub_cashctrl_request(:get, "fiscalperiod/result",
        response_body: {
          "data" => { "profit" => "50000.00", "revenue" => "200000.00" },
        }
      )

      result = CashCtrl::FiscalPeriod.result(id: 1)

      assert result["data"]["profit"]
    end

    it "gets depreciations" do
      stub_cashctrl_request(:get, "fiscalperiod/depreciations.json",
        response_body: {
          "data" => [{ "assetId" => 1, "amount" => "1000.00" }],
        }
      )

      depreciations = CashCtrl::FiscalPeriod.depreciations(id: 1)

      assert_equal 1, depreciations["data"].count
    end

    it "switches fiscal period" do
      stub_cashctrl_request(:post, "fiscalperiod/switch.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::FiscalPeriod.switch(id: 2)

      assert result["success"]
    end

    it "books depreciations" do
      stub_cashctrl_request(:post, "fiscalperiod/bookdepreciations.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::FiscalPeriod.book_depreciations(id: 1)

      assert result["success"]
    end

    it "completes fiscal period" do
      stub_cashctrl_request(:post, "fiscalperiod/complete.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::FiscalPeriod.complete(id: 1)

      assert result["success"]
    end

    it "reopens fiscal period" do
      stub_cashctrl_request(:post, "fiscalperiod/reopen.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::FiscalPeriod.reopen(id: 1)

      assert result["success"]
    end

    it "completes specific months" do
      stub_cashctrl_request(:post, "fiscalperiod/complete_months.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::FiscalPeriod.complete_months(id: 1, months: [1, 2, 3])

      assert result["success"]
    end

    it "reopens specific months" do
      stub_cashctrl_request(:post, "fiscalperiod/reopen_months.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::FiscalPeriod.reopen_months(id: 1, months: [1, 2])

      assert result["success"]
    end
  end
end
