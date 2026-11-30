# frozen_string_literal: true

module CashCtrl
  module Resources
    class Order
      class Category < Base
        api_path "order/category"
        model_class Models::Category

        class << self
          def read_status(id:)
            client.get("#{api_path}/read_status.json", id: id)
          end

          def reorder(...)
            new(client).reorder(...)
          end
        end

        def read_status(id:)
          client.get("#{api_path}/read_status.json", id: id)
        end

        def reorder(ids:, target:, before: nil, type: nil)
          client.post("#{api_path}/reorder.json", api_params(ids: csv(ids), target: target, before: before, type: type))
        end
      end
    end
  end
end
