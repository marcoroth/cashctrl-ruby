# frozen_string_literal: true

require "test_helper"

class CurrencyTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  describe "Currency" do
    it "lists currencies" do
      stub_cashctrl_request(:get, "currency/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "code" => "CHF", "name" => "Swiss Franc" },
            { "id" => 2, "code" => "EUR", "name" => "Euro" },
          ],
          "total" => 2,
        }
      )

      currencies = CashCtrl::Currency.list

      assert_equal 2, currencies.count
      assert_equal "CHF", currencies.first.code
    end

    it "returns exchange rate as BigDecimal" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/currency/exchangerate}).to_return(
        status: 200, body: "0.92", headers: {}
      )

      rate = CashCtrl::Currency.exchange_rate(from: "CHF", to: "EUR")

      assert_instance_of BigDecimal, rate
      assert_equal BigDecimal("0.92"), rate
    end

    it "accepts date parameter for exchange rate" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/currency/exchangerate}).to_return(
        status: 200, body: "0.91", headers: {}
      )

      rate = CashCtrl::Currency.exchange_rate(from: "CHF", to: "EUR", date: "2024-01-15")

      assert_instance_of BigDecimal, rate
    end
  end
end
