# frozen_string_literal: true

require "test_helper"
require "stringio"
require "tmpdir"

class CashCtrlFileTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  describe "CashCtrlFile" do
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

      files = CashCtrl::Resources::CashCtrlFile.list

      assert_equal 2, files.count
      assert_instance_of CashCtrl::Models::File, files.first
      assert_equal "invoice.pdf", files.first.name
    end

    it "gets file content" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/file/get}).to_return(
        status: 200, body: "%PDF-1.4 file content", headers: { "Content-Type" => "application/pdf" }
      )

      content = CashCtrl::Resources::CashCtrlFile.get(id: 1)

      assert_includes content, "%PDF"
    end

    it "prepares file upload" do
      stub = stub_request(:post, "https://testorg.cashctrl.com/api/v1/file/prepare.json")
             .with(body: hash_including("files" => '[{"name":"document.pdf","mimeType":"application/pdf"}]'))
             .to_return(
               status: 200,
               body: { "success" => true, "data" => [{ "fileId" => 100, "writeUrl" => "https://storage.example.com/w" }] }.to_json,
               headers: { "Content-Type" => "application/json" }
             )

      result = CashCtrl::Resources::CashCtrlFile.prepare(mime_type: "application/pdf", name: "document.pdf")

      assert_requested stub
      assert_equal 100, result["data"].first["fileId"]
    end

    it "prepares multiple files and detects mime types" do
      stub = stub_request(:post, "https://testorg.cashctrl.com/api/v1/file/prepare.json")
             .with(body: hash_including(
               "files" => '[{"name":"a.pdf","mimeType":"application/pdf","categoryId":3},{"name":"b.png","mimeType":"image/png"}]'
             )
                  )
             .to_return(status: 200, body: { "success" => true, "data" => [] }.to_json,
               headers: { "Content-Type" => "application/json" }
             )

      CashCtrl::Resources::CashCtrlFile.prepare(files: [{ name: "a.pdf", category_id: 3 }, { name: "b.png" }])

      assert_requested stub
    end

    it "uploads a file with prepare, put and persist" do
      prepare = stub_request(:post, "https://testorg.cashctrl.com/api/v1/file/prepare.json")
                .with(body: hash_including("files" => '[{"name":"receipt.pdf","mimeType":"application/pdf","size":8}]'))
                .to_return(
                  status: 200,
                  body: { "success" => true, "data" => [{ "fileId" => 42, "writeUrl" => "https://storage.example.com/w" }] }.to_json,
                  headers: { "Content-Type" => "application/json" }
                )
      put = stub_request(:put, "https://storage.example.com/w")
            .with(body: "%PDF-1.4", headers: { "Content-Type" => "application/pdf" })
            .to_return(status: 200)
      persist = stub_request(:post, "https://testorg.cashctrl.com/api/v1/file/persist.json")
                .with(body: hash_including("ids" => "42"))
                .to_return(status: 200, body: { "success" => true }.to_json,
                  headers: { "Content-Type" => "application/json" }
                )

      file_id = CashCtrl::Resources::CashCtrlFile.upload(StringIO.new("%PDF-1.4"), name: "receipt.pdf")

      assert_equal 42, file_id
      assert_requested prepare
      assert_requested put
      assert_requested persist
    end

    it "uploads a file from a path without persisting" do
      Dir.mktmpdir do |dir|
        path = ::File.join(dir, "scan.png")
        ::File.binwrite(path, "PNG")

        stub_request(:post, "https://testorg.cashctrl.com/api/v1/file/prepare.json")
          .with(body: hash_including("files" => '[{"name":"scan.png","mimeType":"image/png","size":3}]'))
          .to_return(
            status: 200,
            body: { "success" => true, "data" => [{ "fileId" => 7, "writeUrl" => "https://storage.example.com/w" }] }.to_json,
            headers: { "Content-Type" => "application/json" }
          )
        stub_request(:put, "https://storage.example.com/w").with(body: "PNG").to_return(status: 200)

        assert_equal 7, CashCtrl::Resources::CashCtrlFile.upload(path, persist: false)
        assert_not_requested :post, "https://testorg.cashctrl.com/api/v1/file/persist.json"
      end
    end

    it "follows the redirect when getting file content" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/file/get}).to_return(
        status: 302, headers: { "Location" => "https://storage.example.com/file.pdf" }
      )
      stub_request(:get, "https://storage.example.com/file.pdf").to_return(status: 200, body: "%PDF-1.4")

      assert_equal "%PDF-1.4", CashCtrl::Resources::CashCtrlFile.get(id: 1)
    end

    it "persists files" do
      stub_cashctrl_request(:post, "file/persist.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::Resources::CashCtrlFile.persist(ids: [100, 101])

      assert result["success"]
    end

    it "categorizes files" do
      stub_cashctrl_request(:post, "file/categorize.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::Resources::CashCtrlFile.categorize(ids: [1, 2], target: 5)

      assert result["success"]
    end

    it "empties archive" do
      stub_cashctrl_request(:post, "file/empty_archive.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::Resources::CashCtrlFile.empty_archive

      assert result["success"]
    end

    it "restores files" do
      stub_cashctrl_request(:post, "file/restore.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::Resources::CashCtrlFile.restore(ids: [1, 2])

      assert result["success"]
    end

    it "deletes files" do
      stub_cashctrl_request(:post, "file/delete.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::Resources::CashCtrlFile.delete(ids: [1])

      assert result["success"]
    end
  end
end
