# frozen_string_literal: true

module CashCtrl
  module Resources
    module Inventory
      class Article
        class Category < Base
          api_path "inventory/article/category"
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
