# frozen_string_literal: true

module CashCtrl
  module Resources
    module Inventory
      class Article < Base
        include Attachments

        api_path "inventory/article"
        model_class Models::Article

        def categorize(ids:, target:)
          ids_param = Array(ids).join(",")
          client.post("#{api_path}/categorize.json", ids: ids_param, target: target)
        end
      end
    end
  end
end
