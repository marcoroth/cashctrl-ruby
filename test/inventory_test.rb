# frozen_string_literal: true

require "test_helper"

class InventoryTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  describe "Inventory::Article" do
    it "lists articles" do
      stub_cashctrl_request(:get, "inventory/article/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "name" => "Product A", "unitPrice" => "50.00" },
            { "id" => 2, "name" => "Product B", "unitPrice" => "75.00" },
          ],
          "total" => 2,
        }
      )

      articles = CashCtrl::Resources::Inventory::Article.list

      assert_equal 2, articles.count
      assert_instance_of CashCtrl::Models::Article, articles.first
      assert_equal "Product A", articles.first.name
    end

    it "reads single article" do
      stub_cashctrl_request(:get, "inventory/article/read.json",
        response_body: {
          "data" => { "id" => 1, "name" => "Product A", "unitPrice" => "50.00" },
        }
      )

      article = CashCtrl::Resources::Inventory::Article.read(id: 1)

      assert_instance_of CashCtrl::Models::Article, article
      assert_equal "Product A", article.name
    end

    it "creates article" do
      stub_cashctrl_request(:post, "inventory/article/create.json",
        response_body: { "success" => true, "insertId" => 10 }
      )
      stub_cashctrl_request(:get, "inventory/article/read.json", response_body: { "success" => true, "data" => { "id" => 10 } })

      result = CashCtrl::Resources::Inventory::Article.create(name: "New Product", unitPrice: 100)

      assert_predicate result, :persisted?
    end

    it "categorizes articles" do
      stub_cashctrl_request(:post, "inventory/article/categorize.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::Resources::Inventory::Article.categorize(ids: [1, 2], target: 5)

      assert result["success"]
    end

    it "updates attachments" do
      stub_cashctrl_request(:post, "inventory/article/update_attachments.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::Resources::Inventory::Article.update_attachments(id: 1, file_ids: [10, 20])

      assert result["success"]
    end
  end

  describe "Inventory::Asset" do
    it "lists assets" do
      stub_cashctrl_request(:get, "inventory/asset/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "name" => "Computer", "purchasePrice" => "1500.00" },
            { "id" => 2, "name" => "Furniture", "purchasePrice" => "800.00" },
          ],
          "total" => 2,
        }
      )

      assets = CashCtrl::Resources::Inventory::Asset.list

      assert_equal 2, assets.count
      assert_instance_of CashCtrl::Models::Asset, assets.first
    end

    it "reads single asset" do
      stub_cashctrl_request(:get, "inventory/asset/read.json",
        response_body: {
          "data" => { "id" => 1, "name" => "Computer", "purchasePrice" => "1500.00" },
        }
      )

      asset = CashCtrl::Resources::Inventory::Asset.read(id: 1)

      assert_instance_of CashCtrl::Models::Asset, asset
      assert_equal "Computer", asset.name
    end

    it "categorizes assets" do
      stub_cashctrl_request(:post, "inventory/asset/categorize.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::Resources::Inventory::Asset.categorize(ids: [1, 2], target: 3)

      assert result["success"]
    end

    it "updates attachments" do
      stub_cashctrl_request(:post, "inventory/asset/update_attachments.json",
        response_body: { "success" => true }
      )

      result = CashCtrl::Resources::Inventory::Asset.update_attachments(id: 1, file_ids: [5])

      assert result["success"]
    end
  end

  describe "Inventory::Unit" do
    it "lists units" do
      stub_cashctrl_request(:get, "inventory/unit/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "name" => "Piece" },
            { "id" => 2, "name" => "Hour" },
            { "id" => 3, "name" => "Kilogram" },
          ],
          "total" => 3,
        }
      )

      units = CashCtrl::Resources::Inventory::Unit.list

      assert_equal 3, units.count
      assert_instance_of CashCtrl::Models::Unit, units.first
      assert_equal "Piece", units.first.name
    end

    it "creates unit" do
      stub_cashctrl_request(:post, "inventory/unit/create.json",
        response_body: { "success" => true, "insertId" => 4 }
      )
      stub_cashctrl_request(:get, "inventory/unit/read.json", response_body: { "success" => true, "data" => { "id" => 4 } })

      result = CashCtrl::Resources::Inventory::Unit.create(name: "Liter")

      assert_predicate result, :persisted?
    end
  end
end
