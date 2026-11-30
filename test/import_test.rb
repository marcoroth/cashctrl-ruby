# frozen_string_literal: true

require "test_helper"

class ImportTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  def json_response(body)
    { status: 200, body: body.to_json, headers: { "Content-Type" => "application/json" } }
  end

  {
    "person/import" => CashCtrl::Resources::Person::Import,
    "inventory/article/import" => CashCtrl::Resources::Inventory::Article::Import,
  }.each do |path, resource|
    describe resource.name do
      it "creates an import session from an uploaded file" do
        stub = stub_request(:post, "https://testorg.cashctrl.com/api/v1/#{path}/create.json")
               .with(body: hash_including("fileId" => "314", "categoryId" => "2"))
               .to_return(json_response("success" => true, "insertId" => 21))

        result = resource.create(file_id: 314, category_id: 2)

        assert_equal 21, result["insertId"]
        assert_requested stub
      end

      it "defines the column mapping as JSON" do
        mapping = [{ from: "Name", to: "name" }]
        stub = stub_request(:post, "https://testorg.cashctrl.com/api/v1/#{path}/mapping.json")
               .with(body: hash_including("id" => "21", "mapping" => mapping.to_json))
               .to_return(json_response("success" => true))

        assert resource.mapping(id: 21, mapping: mapping)["success"]
        assert_requested stub
      end

      it "lists the mapping fields" do
        stub = stub_request(:get, %r{https://testorg\.cashctrl\.com/api/v1/#{Regexp.escape(path)}/mapping_combo\.json})
               .to_return(json_response("data" => [{ "value" => "name" }]))

        assert_equal "name", resource.mapping_combo["data"].first["value"]
        assert_requested stub
      end

      it "previews the import" do
        stub = stub_request(:get, "https://testorg.cashctrl.com/api/v1/#{path}/preview.json")
               .with(query: hash_including("id" => "21"))
               .to_return(json_response("data" => []))

        resource.preview(id: 21)

        assert_requested stub
      end

      it "executes the import for selected rows" do
        stub = stub_request(:post, "https://testorg.cashctrl.com/api/v1/#{path}/execute.json")
               .with(body: hash_including("id" => "21", "indexes" => "0,2"))
               .to_return(json_response("success" => true))

        assert resource.execute(id: 21, indexes: [0, 2])["success"]
        assert_requested stub
      end

      it "does not support list" do
        assert_raises(NotImplementedError) { resource.list }
      end
    end
  end
end
