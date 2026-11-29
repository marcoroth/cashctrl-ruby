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

      result = CashCtrl::Order.create(
        associateId: 1,
        categoryId: 1,
        items: [{ accountId: 100, name: "Service", unitPrice: 100 }].to_json
      )

      assert result["success"]
      assert_equal 456, result["insertId"]
    end

    it "updates order status" do
      stub_cashctrl_request(:post, "order/update_status.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::Order.update_status(id: 1, status: "S")

      assert result["success"]
    end

    it "continues recurring order" do
      stub_cashctrl_request(:post, "order/continue.json",
        response_body: { "success" => true, "insertId" => 789 }
      )

      result = CashCtrl::Order.continue(id: 1)

      assert result["success"]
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

    it "adds to dossier" do
      stub_cashctrl_request(:post, "order/dossier_add.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::Order.dossier_add(id: 1, dossier_ids: [10, 20])

      assert result["success"]
    end

    it "removes from dossier" do
      stub_cashctrl_request(:post, "order/dossier_remove.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::Order.dossier_remove(id: 1, dossier_ids: [10])

      assert result["success"]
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

    it "reads document as PDF" do
      stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/order/document/read\.pdf}).to_return(
        status: 200, body: "%PDF-1.4", headers: { "Content-Type" => "application/pdf" }
      )

      pdf = CashCtrl::Order::Document.read_pdf(id: 1)

      assert_includes pdf, "%PDF"
    end

    it "sends document via email" do
      stub_cashctrl_request(:post, "order/document/mail.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::Order::Document.mail(id: 1, recipient_email: "client@example.com")

      assert result["success"]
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
