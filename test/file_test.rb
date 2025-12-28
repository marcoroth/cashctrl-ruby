# frozen_string_literal: true

require "test_helper"

class CashctrlFileTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    Cashctrl.reset!
  end

  describe "CashctrlFile" do
    it "lists files" do
      stub_cashctrl_request(:get, "file/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "name" => "invoice.pdf", "mimeType" => "application/pdf" },
            { "id" => 2, "name" => "receipt.jpg", "mimeType" => "image/jpeg" },
          ],
          "total" => 2,
        }
      )

      files = Cashctrl::Resources::CashctrlFile.list

      assert_equal 2, files.count
      assert_instance_of Cashctrl::Models::File, files.first
      assert_equal "invoice.pdf", files.first.name
    end

    it "gets file content" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/file/get}).to_return(
        status: 200, body: "%PDF-1.4 file content", headers: { "Content-Type" => "application/pdf" }
      )

      content = Cashctrl::Resources::CashctrlFile.get(id: 1)

      assert_includes content, "%PDF"
    end

    it "prepares file upload" do
      stub_cashctrl_request(:post, "file/prepare.json",
        response_body: {
          "success" => true,
          "insertId" => 100,
          "uploadUrl" => "https://example.com/upload",
        }
      )

      result = Cashctrl::Resources::CashctrlFile.prepare(mime_type: "application/pdf", name: "document.pdf")

      assert result["success"]
      assert_equal 100, result["insertId"]
    end

    it "persists files" do
      stub_cashctrl_request(:post, "file/persist.json",
        response_body: { "success" => true }
      )

      result = Cashctrl::Resources::CashctrlFile.persist(ids: [100, 101])

      assert result["success"]
    end

    it "categorizes files" do
      stub_cashctrl_request(:post, "file/categorize.json",
        response_body: { "success" => true }
      )

      result = Cashctrl::Resources::CashctrlFile.categorize(ids: [1, 2], target: 5)

      assert result["success"]
    end

    it "empties archive" do
      stub_cashctrl_request(:post, "file/empty_archive.json",
        response_body: { "success" => true }
      )

      result = Cashctrl::Resources::CashctrlFile.empty_archive

      assert result["success"]
    end

    it "restores files" do
      stub_cashctrl_request(:post, "file/restore.json",
        response_body: { "success" => true }
      )

      result = Cashctrl::Resources::CashctrlFile.restore(ids: [1, 2])

      assert result["success"]
    end

    it "deletes files" do
      stub_cashctrl_request(:post, "file/delete.json",
        response_body: { "success" => true }
      )

      result = Cashctrl::Resources::CashctrlFile.delete(ids: [1])

      assert result["success"]
    end
  end
end
