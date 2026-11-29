# frozen_string_literal: true

module CashCtrl
  module Resources
    module Inventory
      class Unit < Base
        api_path "inventory/unit"
        model_class Models::Unit
      end
    end
  end
end
