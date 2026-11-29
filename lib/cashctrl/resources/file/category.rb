# frozen_string_literal: true

module CashCtrl
  module Resources
    class CashCtrlFile
      class Category < Base
        api_path "file/category"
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
