# frozen_string_literal: true

require "test_helper"

class HistoryTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    Cashctrl.reset!
  end

  describe "History" do
    it "lists history entries" do
      stub_cashctrl_request(:get, "history/list.json",
        response_body: {
          "data" => [
            {
              "id" => 1,
              "action" => "CREATE",
              "entityType" => "ACCOUNT",
              "entityId" => 100,
              "created" => "2024-01-15 10:30:00",
            },
            {
              "id" => 2,
              "action" => "UPDATE",
              "entityType" => "PERSON",
              "entityId" => 50,
              "created" => "2024-01-15 11:00:00",
            },
          ],
          "total" => 2,
        }
      )

      history = Cashctrl::Resources::History.list

      assert_equal 2, history.count
      assert_instance_of Cashctrl::Models::History, history.first
      assert_equal "CREATE", history.first.action
    end

    it "filters by entity type" do
      stub_cashctrl_request(:get, "history/list.json",
        response_body: {
          "data" => [
            { "id" => 1, "action" => "CREATE", "entityType" => "ACCOUNT", "entityId" => 100 },
          ],
          "total" => 1,
        }
      )

      history = Cashctrl::Resources::History.list(entityType: "ACCOUNT")

      assert_equal 1, history.count
      assert_equal "ACCOUNT", history.first.entity_type
    end

    it "raises NotImplementedError for read" do
      assert_raises(NotImplementedError) do
        Cashctrl::Resources::History.read(id: 1)
      end
    end

    it "raises NotImplementedError for create" do
      assert_raises(NotImplementedError) do
        Cashctrl::Resources::History.create(action: "TEST")
      end
    end

    it "raises NotImplementedError for update" do
      assert_raises(NotImplementedError) do
        Cashctrl::Resources::History.update(id: 1, action: "TEST")
      end
    end

    it "raises NotImplementedError for delete" do
      assert_raises(NotImplementedError) do
        Cashctrl::Resources::History.delete(ids: [1])
      end
    end
  end
end
