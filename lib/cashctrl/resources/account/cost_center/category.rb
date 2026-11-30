# frozen_string_literal: true

module CashCtrl
  module Resources
    class Account
      class CostCenter
        class Category < Base
          api_path "account/costcenter/category"
          model_class Models::Category

          class << self
            def tree
              client.get("#{api_path}/tree.json")
            end
          end

          def tree
            client.get("#{api_path}/tree.json")
          end
        end
      end
    end
  end
end
