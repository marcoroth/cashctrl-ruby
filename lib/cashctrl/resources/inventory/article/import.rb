# frozen_string_literal: true

module CashCtrl
  module Resources
    module Inventory
      class Article
        class Import < ImportSession
          api_path "inventory/article/import"
        end
      end
    end
  end
end
