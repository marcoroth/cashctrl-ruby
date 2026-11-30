# frozen_string_literal: true

require "test_helper"

class DelegationTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  it "delegates class methods to a resource instance on the default client" do
    stub = stub_request(:post, "https://testorg.cashctrl.com/api/v1/person/categorize.json")
           .with(body: hash_including("ids" => "1,2", "target" => "5"))
           .to_return(
             status: 200,
             body: { "success" => true }.to_json,
             headers: { "Content-Type" => "application/json" }
           )

    result = CashCtrl::Person.categorize(ids: [1, 2], target: 5)

    assert result["success"]
    assert_requested stub
  end

  it "responds to instance methods at the class level" do
    assert_respond_to CashCtrl::Person, :categorize
    assert_respond_to CashCtrl::Resources::Account::Category, :tree
  end

  it "does not delegate private instance methods" do
    refute_respond_to CashCtrl::Journal, :resolve_account_id
    assert_raises(NoMethodError) { CashCtrl::Journal.resolve_account_id(1) }
  end

  it "raises NoMethodError for unknown methods" do
    assert_raises(NoMethodError) { CashCtrl::Person.unknown_method }
  end
end
