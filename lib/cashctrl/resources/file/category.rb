# frozen_string_literal: true

module CashCtrl
  module Resources
    class CashCtrlFile
      class Category < Base
        api_path "file/category"
        model_class Models::Category

        class << self
          def tree(...)
            new(client).tree(...)
          end
        end

        def tree(id: nil)
          client.get("#{api_path}/tree.json", api_params(id: id))
        end
      end
    end
  end
end
