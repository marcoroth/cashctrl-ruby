# frozen_string_literal: true

require "test_helper"

class ReorderTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  {
    "customfield" => CashCtrl::Resources::CustomField,
    "customfield/group" => CashCtrl::Resources::CustomField::Group,
    "report/collection" => CashCtrl::Resources::Report::Collection,
    "report/element" => CashCtrl::Resources::Report::Element,
    "salary/status" => CashCtrl::Resources::Salary::Status,
    "order/category" => CashCtrl::Resources::Order::Category,
  }.each do |path, resource|
    it "reorders #{path} relative to a target" do
      stub = stub_request(:post, "https://testorg.cashctrl.com/api/v1/#{path}/reorder.json")
             .with(body: hash_including("ids" => "3,1", "target" => "2", "before" => "false"))
             .to_return(
               status: 200,
               body: { "success" => true }.to_json,
               headers: { "Content-Type" => "application/json" }
             )

      result = resource.reorder(ids: [3, 1], target: 2, before: false)

      assert result["success"]
      assert_requested stub
    end
  end

  it "passes the category type when reordering order categories" do
    stub = stub_request(:post, "https://testorg.cashctrl.com/api/v1/order/category/reorder.json")
           .with(body: hash_including("ids" => "3", "target" => "2", "type" => "PURCHASE"))
           .to_return(
             status: 200,
             body: { "success" => true }.to_json,
             headers: { "Content-Type" => "application/json" }
           )

    result = CashCtrl::Resources::Order::Category.reorder(ids: 3, target: 2, type: "PURCHASE")

    assert result["success"]
    assert_requested stub
  end
end
