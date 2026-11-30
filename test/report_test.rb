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

      assert_equal 1, tree.count
      assert_instance_of CashCtrl::Models::Report, tree.first
      assert_equal "Financial Reports", tree.first.name
      assert_equal 2, tree.first.children.count
      assert_instance_of CashCtrl::Models::Report, tree.first.children.first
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
        CashCtrl::Report.update(1, name: "Test")
      end
    end

    it "raises NotImplementedError for delete" do
      assert_raises(NotImplementedError) do
        CashCtrl::Report.delete(1)
      end
    end
  end

  describe "Report::Collection" do
    it "reads collection meta data by collectionId" do
      stub = stub_request(:get, "https://testorg.cashctrl.com/api/v1/report/collection/meta.json")
             .with(query: hash_including("collectionId" => "3", "fiscalPeriod" => "25"))
             .to_return(
               status: 200,
               body: { "success" => true, "data" => { "name" => "Balance sheet" } }.to_json,
               headers: { "Content-Type" => "application/json" }
             )

      meta = CashCtrl::Report::Collection.meta(id: 3, fiscal_period: 25)

      assert_equal "Balance sheet", meta["data"]["name"]
      assert_requested stub
    end

    it "downloads a collection as PDF" do
      stub = stub_request(:get, "https://testorg.cashctrl.com/api/v1/report/collection/download.pdf")
             .with(query: hash_including("collectionId" => "3", "startDate" => "2028-01-01", "endDate" => "2028-06-30"))
             .to_return(status: 200, body: "%PDF-1.4")

      pdf = CashCtrl::Report::Collection.download_pdf(id: 3, start_date: "2028-01-01", end_date: "2028-06-30")

      assert_equal "%PDF-1.4", pdf
      assert_requested stub
    end

    it "downloads the annual report by fiscalPeriodId" do
      stub = stub_request(:get, "https://testorg.cashctrl.com/api/v1/report/collection/download_annualreport.pdf")
             .with(query: hash_including("fiscalPeriodId" => "25"))
             .to_return(status: 200, body: "%PDF-1.4")

      pdf = CashCtrl::Report::Collection.download_annual_report(fiscal_period_id: 25)

      assert_equal "%PDF-1.4", pdf
      assert_requested stub
    end
  end

  describe "Report::Element" do
    it "reads element data by elementId" do
      stub = stub_request(:get, "https://testorg.cashctrl.com/api/v1/report/element/data.json")
             .with(query: hash_including("elementId" => "9", "language" => "de"))
             .to_return(
               status: 200,
               body: { "success" => true, "data" => [] }.to_json,
               headers: { "Content-Type" => "application/json" }
             )

      data = CashCtrl::Report::Element.data(id: 9, language: "de")

      assert data["success"]
      assert_requested stub
    end

    it "downloads an element as XML" do
      stub = stub_request(:get, "https://testorg.cashctrl.com/api/v1/report/element/download.xml")
             .with(query: hash_including("elementId" => "9"))
             .to_return(status: 200, body: "<report/>")

      xml = CashCtrl::Report::Element.download_xml(id: 9)

      assert_equal "<report/>", xml
      assert_requested stub
    end
  end
end
