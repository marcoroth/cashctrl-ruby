# frozen_string_literal: true

require "test_helper"

class OrderTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  describe "Order" do
    it "lists orders" do
      stub_cashctrl_request(:get, "order/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "nr" => "INV-001", "associateId" => 10, "total" => "100.00" },
            { "id" => 2, "nr" => "INV-002", "associateId" => 20, "total" => "200.00" },
          ],
          "total" => 2,
        }
      )

      orders = CashCtrl::Order.list

      assert_equal 2, orders.count
      assert_instance_of CashCtrl::Models::Order, orders.first
    end

    it "creates order" do
      stub_cashctrl_request(:post, "order/create.json",
        response_body: { "success" => true, "insertId" => 456 }
      )
      stub_cashctrl_request(:get, "order/read.json", response_body: { "success" => true, "data" => { "id" => 456 } })

      result = CashCtrl::Order.create(
        associateId: 1,
        categoryId: 1,
        items: [{ accountId: 100, name: "Service", unitPrice: 100 }].to_json
      )

      assert_predicate result, :persisted?
      assert_equal 456, result.id
    end

    it "updates order status" do
      stub = stub_request(:post, "https://testorg.cashctrl.com/api/v1/order/update_status.json")
             .with(body: hash_including("ids" => "1,2", "statusId" => "16"))
             .to_return(
               status: 200,
               body: { "success" => true }.to_json,
               headers: { "Content-Type" => "application/json" }
             )

      result = CashCtrl::Order.update_status(ids: [1, 2], status_id: 16)

      assert result["success"]
      assert_requested stub
    end

    it "updates order recurrence" do
      stub = stub_request(:post, "https://testorg.cashctrl.com/api/v1/order/update_recurrence.json")
             .with(body: hash_including("id" => "1", "recurrence" => "MONTHLY", "startDate" => "2028-01-01"))
             .to_return(
               status: 200,
               body: { "success" => true }.to_json,
               headers: { "Content-Type" => "application/json" }
             )

      result = CashCtrl::Order.update_recurrence(id: 1, recurrence: "MONTHLY", start_date: "2028-01-01")

      assert result["success"]
      assert_requested stub
    end

    it "continues orders into another category" do
      stub = stub_request(:post, "https://testorg.cashctrl.com/api/v1/order/continue.json")
             .with(body: hash_including("ids" => "1,2", "categoryId" => "4", "date" => "2028-01-01"))
             .to_return(
               status: 200,
               body: { "success" => true, "insertIds" => [3, 4] }.to_json,
               headers: { "Content-Type" => "application/json" }
             )

      result = CashCtrl::Order.continue(ids: [1, 2], category_id: 4, date: "2028-01-01")

      assert result["success"]
      assert_requested stub
    end

    it "gets order dossier" do
      stub_cashctrl_request(:get, "order/dossier.json",
        response_body: {
          "data" => [{ "id" => 100, "name" => "Related Doc" }],
        }
      )

      dossier = CashCtrl::Order.dossier(id: 1)

      assert_equal 1, dossier["data"].count
    end

    it "adds orders to a dossier" do
      stub = stub_request(:post, "https://testorg.cashctrl.com/api/v1/order/dossier_add.json")
             .with(body: hash_including("groupId" => "7", "ids" => "10,20"))
             .to_return(
               status: 200,
               body: { "success" => true }.to_json,
               headers: { "Content-Type" => "application/json" }
             )

      result = CashCtrl::Order.dossier_add(group_id: 7, ids: [10, 20])

      assert result["success"]
      assert_requested stub
    end

    it "removes orders from a dossier" do
      stub = stub_request(:post, "https://testorg.cashctrl.com/api/v1/order/dossier_remove.json")
             .with(body: hash_including("groupId" => "7", "ids" => "10"))
             .to_return(
               status: 200,
               body: { "success" => true }.to_json,
               headers: { "Content-Type" => "application/json" }
             )

      result = CashCtrl::Order.dossier_remove(group_id: 7, ids: 10)

      assert result["success"]
      assert_requested stub
    end

    it "updates order attachments" do
      stub = stub_request(:post, "https://testorg.cashctrl.com/api/v1/order/update_attachments.json")
             .with(body: hash_including("id" => "1", "fileIds" => "5,6"))
             .to_return(
               status: 200,
               body: { "success" => true }.to_json,
               headers: { "Content-Type" => "application/json" }
             )

      result = CashCtrl::Order.update_attachments(id: 1, file_ids: [5, 6])

      assert result["success"]
      assert_requested stub
    end
  end

  describe "Order::Document" do
    it "reads order document" do
      stub_cashctrl_request(:get, "order/document/read.json",
        response_body: {
          "data" => { "id" => 1, "orderId" => 100, "html" => "<html></html>" },
        }
      )

      doc = CashCtrl::Order::Document.read(id: 1)

      assert_instance_of CashCtrl::Models::OrderDocument, doc
    end

    it "reads documents as PDF" do
      stub = stub_request(:get, "https://testorg.cashctrl.com/api/v1/order/document/read.pdf")
             .with(query: hash_including("ids" => "1,2"))
             .to_return(
               status: 200,
               body: "%PDF-1.4",
               headers: { "Content-Type" => "application/pdf" }
             )

      pdf = CashCtrl::Order::Document.read_pdf(ids: [1, 2])

      assert_includes pdf, "%PDF"
      assert_requested stub
    end

    it "reads documents as ZIP" do
      stub = stub_request(:get, "https://testorg.cashctrl.com/api/v1/order/document/read.zip")
             .with(query: hash_including("ids" => "1,2"))
             .to_return(
               status: 200,
               body: "PK",
               headers: { "Content-Type" => "application/zip" }
             )

      zip = CashCtrl::Order::Document.read_zip(ids: [1, 2])

      assert_equal "PK", zip
      assert_requested stub
    end

    it "sends documents via email" do
      stub = stub_request(:post, "https://testorg.cashctrl.com/api/v1/order/document/mail.json")
             .with(
               body: hash_including(
                 "orderIds" => "1",
                 "mailFrom" => "billing@example.com",
                 "mailTo" => "client@example.com",
                 "mailSubject" => "Invoice",
                 "mailText" => "Please find attached",
                 "isCopyToMe" => "true"
               )
             )
             .to_return(
               status: 200,
               body: { "success" => true }.to_json,
               headers: { "Content-Type" => "application/json" }
             )

      result = CashCtrl::Order::Document.mail(
        order_ids: 1,
        mail_from: "billing@example.com",
        mail_to: "client@example.com",
        mail_subject: "Invoice",
        mail_text: "Please find attached",
        is_copy_to_me: true
      )

      assert result["success"]
      assert_requested stub
    end
  end

  describe "Order::Payment" do
    it "downloads a payment file" do
      stub = stub_request(:get, "https://testorg.cashctrl.com/api/v1/order/payment/download")
             .with(query: hash_including("orderIds" => "1,2", "date" => "2028-01-31", "isCombine" => "true"))
             .to_return(
               status: 200,
               body: "<Document/>",
               headers: { "Content-Type" => "application/xml" }
             )

      file = CashCtrl::Order::Payment.download(order_ids: [1, 2], date: "2028-01-31", is_combine: true)

      assert_equal "<Document/>", file
      assert_requested stub
    end
  end

  describe "Order::Category" do
    it "lists order categories" do
      stub_cashctrl_request(:get, "order/category/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "name" => "Invoices" },
            { "id" => 2, "name" => "Quotes" },
          ],
          "total" => 2,
        }
      )

      categories = CashCtrl::Order::Category.list

      assert_equal 2, categories.count
    end
  end
end
