# frozen_string_literal: true

require "test_helper"

class SettingTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  describe "Setting" do
    it "reads all settings" do
      stub_cashctrl_request(:get, "setting/read.json",
        response_body: {
          "companyName" => "My Company",
          "defaultCurrencyId" => 1,
          "fiscalPeriodId" => 5,
          "language" => "de",
        }
      )

      settings = CashCtrl::Setting.read

      assert_equal "My Company", settings["companyName"]
      assert_equal 1, settings["defaultCurrencyId"]
    end

    it "gets specific setting value" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/setting/get}).to_return(
        status: 200, body: "My Company Name", headers: {}
      )

      value = CashCtrl::Setting.get(name: "companyName")

      assert_equal "My Company Name", value
    end

    it "updates settings by name without an id" do
      stub = stub_request(:post, "https://testorg.cashctrl.com/api/v1/setting/update.json")
             .with { |request| URI.decode_www_form(request.body).to_h.except("lang") == { "companyName" => "New Company Name" } }
             .to_return(
               status: 200,
               body: { "success" => true }.to_json,
               headers: { "Content-Type" => "application/json" }
             )

      result = CashCtrl::Setting.update(companyName: "New Company Name")

      assert result["success"]
      assert_requested stub
    end

    it "raises NotImplementedError for list" do
      assert_raises(NotImplementedError) do
        CashCtrl::Setting.list
      end
    end

    it "raises NotImplementedError for create" do
      assert_raises(NotImplementedError) do
        CashCtrl::Setting.create(name: "test")
      end
    end

    it "raises NotImplementedError for delete" do
      assert_raises(NotImplementedError) do
        CashCtrl::Setting.delete(ids: [1])
      end
    end
  end
end
