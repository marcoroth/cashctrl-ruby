# frozen_string_literal: true

module CashCtrl
  module Resources
    module Salary
      class Category < Base
        api_path "salary/category"
        model_class Models::Category

        def self.tree(...)
          new(client).tree(...)
        end

        def tree(id: nil)
          client.get("#{api_path}/tree.json", api_params(id: id))
        end
      end
    end
  end
end
