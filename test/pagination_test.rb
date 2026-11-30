# frozen_string_literal: true

require "test_helper"

class PaginationTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    Cashctrl.reset!
  end

  def json_response(body)
    { status: 200, body: body.to_json, headers: { "Content-Type" => "application/json" } }
  end

  def accounts(range)
    range.map { |i| { "id" => i, "number" => (1000 + i).to_s, "name" => "Account #{i}" } }
  end

  describe "all" do
    it "fetches every page" do
      first = stub_request(:get, "https://testorg.cashctrl.com/api/v1/account/list.json")
              .with(query: hash_including("start" => "0", "limit" => "100"))
              .to_return(json_response("data" => accounts(1..100), "total" => 150))
      second = stub_request(:get, "https://testorg.cashctrl.com/api/v1/account/list.json")
               .with(query: hash_including("start" => "100", "limit" => "100"))
               .to_return(json_response("data" => accounts(101..150), "total" => 150))

      result = Cashctrl::Account.all

      assert_requested first
      assert_requested second
      assert_equal 150, result.size
      assert_equal 150, result.total
      assert_equal 150, result.last.id
    end

    it "uses limit as the page size" do
      stub_request(:get, "https://testorg.cashctrl.com/api/v1/account/list.json")
        .with(query: hash_including("start" => "0", "limit" => "2"))
        .to_return(json_response("data" => accounts(1..2), "total" => 3))
      stub_request(:get, "https://testorg.cashctrl.com/api/v1/account/list.json")
        .with(query: hash_including("start" => "2", "limit" => "2"))
        .to_return(json_response("data" => accounts(3..3), "total" => 3))

      assert_equal [1, 2, 3], Cashctrl::Account.all(limit: 2).map(&:id)
    end

    it "stops after one page when the response has no total" do
      stub = stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/account/category/list\.json})
             .to_return(json_response("data" => [{ "id" => 1 }]))

      assert_equal 1, Cashctrl::Resources::Account::Category.all.size
      assert_requested stub, times: 1
    end
  end

  describe "Account.find_by_number" do
    it "finds accounts beyond the first page" do
      stub_request(:get, "https://testorg.cashctrl.com/api/v1/account/list.json")
        .with(query: hash_including("start" => "0"))
        .to_return(json_response("data" => accounts(1..100), "total" => 101))
      stub_request(:get, "https://testorg.cashctrl.com/api/v1/account/list.json")
        .with(query: hash_including("start" => "100"))
        .to_return(json_response("data" => [{ "id" => 999, "number" => 6500, "name" => "Office" }], "total" => 101))

      assert_equal 999, Cashctrl::Account.find_by_number("6500").id
    end
  end
end
