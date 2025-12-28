# frozen_string_literal: true

require "test_helper"

class SettingTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    Cashctrl.reset!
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

      settings = Cashctrl::Setting.read

      assert_equal "My Company", settings["companyName"]
      assert_equal 1, settings["defaultCurrencyId"]
    end

    it "gets specific setting value" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/setting/get}).to_return(
        status: 200, body: "My Company Name", headers: {}
      )

      value = Cashctrl::Setting.get(name: "companyName")

      assert_equal "My Company Name", value
    end

    it "updates settings" do
      stub_cashctrl_request(:post, "setting/update.json",
        response_body: { "success" => true }
      )

      result = Cashctrl::Setting.update(id: 1, companyName: "New Company Name")

      assert result["success"]
    end

    it "raises NotImplementedError for list" do
      assert_raises(NotImplementedError) do
        Cashctrl::Setting.list
      end
    end

    it "raises NotImplementedError for create" do
      assert_raises(NotImplementedError) do
        Cashctrl::Setting.create(name: "test")
      end
    end

    it "raises NotImplementedError for delete" do
      assert_raises(NotImplementedError) do
        Cashctrl::Setting.delete(ids: [1])
      end
    end
  end
end
