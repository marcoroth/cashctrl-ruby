# frozen_string_literal: true

require "test_helper"

class ReportTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  describe "Report" do
    it "gets report tree" do
      stub_cashctrl_request(:get, "report/tree.json",
        response_body: {
          "data" => [
            {
              "id" => 1,
              "name" => "Financial Reports",
              "children" => [
                { "id" => 10, "name" => "Balance Sheet" },
                { "id" => 11, "name" => "Income Statement" },
              ],
            },
          ],
        }
      )

      tree = CashCtrl::Report.tree

      assert_equal 1, tree["data"].count
      assert_equal "Financial Reports", tree["data"].first["name"]
      assert_equal 2, tree["data"].first["children"].count
    end

    it "raises NotImplementedError for list" do
      assert_raises(NotImplementedError) do
        CashCtrl::Report.list
      end
    end

    it "raises NotImplementedError for read" do
      assert_raises(NotImplementedError) do
        CashCtrl::Report.read(id: 1)
      end
    end

    it "raises NotImplementedError for create" do
      assert_raises(NotImplementedError) do
        CashCtrl::Report.create(name: "Test")
      end
    end

    it "raises NotImplementedError for update" do
      assert_raises(NotImplementedError) do
        CashCtrl::Report.update(id: 1, name: "Test")
      end
    end

    it "raises NotImplementedError for delete" do
      assert_raises(NotImplementedError) do
        CashCtrl::Report.delete(ids: [1])
      end
    end
  end
end
