# frozen_string_literal: true

module Cashctrl
  module Resources
    class Order
      class Category < Base
        api_path "order/category"
        model_class Models::Category

        class << self
          def read_status(id:)
            client.get("#{api_path}/read_status.json", id: id)
          end

          def reorder(ids:)
            ids_param = Array(ids).join(",")
            client.post("#{api_path}/reorder.json", ids: ids_param)
          end
        end

        def read_status(id:)
          client.get("#{api_path}/read_status.json", id: id)
        end

        def reorder(ids:)
          ids_param = Array(ids).join(",")
          client.post("#{api_path}/reorder.json", ids: ids_param)
        end
      end
    end
  end
end
