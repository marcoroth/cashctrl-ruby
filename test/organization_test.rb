# frozen_string_literal: true

require "test_helper"

class OrganizationTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  it "downloads the organization logo" do
    stub = stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/domain/current/logo})
           .to_return(status: 200, body: "\x89PNG", headers: { "Content-Type" => "image/png" })

    assert_equal "\x89PNG".b, CashCtrl::Organization.logo.b
    assert_requested stub
  end
end
