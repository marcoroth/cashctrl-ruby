# frozen_string_literal: true

module CashCtrl
  module Resources
    class Account
      class CostCenter
        class Category < Base
          api_path "account/costcenter/category"
          model_class Models::Category

          def tree(id = nil)
            tree_collection(client.get("#{api_path}/tree.json", api_params(id: id)))
          end
        end
      end
    end
  end
end
