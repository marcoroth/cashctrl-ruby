# frozen_string_literal: true

require "test_helper"

class TextTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  describe "Text" do
    it "lists text templates" do
      stub_cashctrl_request(:get, "text/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "name" => "Invoice Footer", "text" => "Thank you for your business" },
            { "id" => 2, "name" => "Payment Terms", "text" => "Payment due in 30 days" },
          ],
          "total" => 2,
        }
      )

      texts = CashCtrl::Text.list

      assert_equal 2, texts.count
      assert_instance_of CashCtrl::Models::Text, texts.first
      assert_equal "Invoice Footer", texts.first.name
    end

    it "reads single text template" do
      stub_cashctrl_request(:get, "text/read.json",
        response_body: {
          "data" => { "id" => 1, "name" => "Invoice Footer", "text" => "Thank you for your business" },
        }
      )

      text = CashCtrl::Text.read(id: 1)

      assert_instance_of CashCtrl::Models::Text, text
      assert_equal "Invoice Footer", text.name
    end

    it "creates text template" do
      stub_cashctrl_request(:post, "text/create.json",
        response_body: { "success" => true, "insertId" => 10 }
      )
      stub_cashctrl_request(:get, "text/read.json", response_body: { "success" => true, "data" => { "id" => 10 } })

      result = CashCtrl::Text.create(name: "New Template", text: "Template content")

      assert_predicate result, :persisted?
    end

    it "updates text template" do
      stub_cashctrl_request(:get, "text/read.json", response_body: { "success" => true, "data" => { "id" => 1, "name" => "Greeting", "text" => "Hello" } })
      update = stub_request(:post, "https://testorg.cashctrl.com/api/v1/text/update.json")
               .with(body: hash_including({ "id" => "1", "text" => "Updated content" }))
               .to_return(status: 200, body: { "success" => true }.to_json, headers: { "Content-Type" => "application/json" })

      result = CashCtrl::Text.update(id: 1, text: "Updated content")

      assert_instance_of CashCtrl::Models::Text, result
      assert_requested update
    end

    it "deletes text templates" do
      stub_cashctrl_request(:post, "text/delete.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::Text.delete(ids: [1, 2])

      assert result["success"]
    end
  end
end
