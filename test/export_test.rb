# frozen_string_literal: true

require "test_helper"

class ExportTest < Minitest::Spec
  before do
    setup_test_client
    @client = Cashctrl::Client.new(org: "testorg", api_key: "testkey")
  end

  after do
    Cashctrl.reset!
  end

  describe "Export formats" do
    it "exports accounts to CSV" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/account/list\.csv}).to_return(
        status: 200, body: "id,number,name\n1,1000,Cash", headers: { "Content-Type" => "text/csv" }
      )

      csv = @client.accounts.list_csv

      assert_includes csv, "id,number,name"
      assert_includes csv, "1,1000,Cash"
    end

    it "exports accounts to XLSX" do
      xlsx_content = "PK\x03\x04" # XLSX is a ZIP file

      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/account/list\.xlsx}).to_return(
        status: 200, body: xlsx_content, headers: { "Content-Type" => "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" }
      )

      xlsx = @client.accounts.list_xlsx

      assert_includes xlsx, "PK"
    end

    it "exports accounts to PDF" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/account/list\.pdf}).to_return(
        status: 200, body: "%PDF-1.4", headers: { "Content-Type" => "application/pdf" }
      )

      pdf = @client.accounts.list_pdf

      assert_includes pdf, "%PDF"
    end
  end
end
