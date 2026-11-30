# frozen_string_literal: true

module CashCtrl
  module Resources
    module Inventory
      class Asset < Base
        include Attachments

        api_path "inventory/asset"
        model_class Models::Asset

        def categorize(ids:, target:)
          ids_param = Array(ids).join(",")
          client.post("#{api_path}/categorize.json", ids: ids_param, target: target)
        end
      end
    end
  end
end
