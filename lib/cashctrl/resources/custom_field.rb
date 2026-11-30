# frozen_string_literal: true

module CashCtrl
  module Resources
    class CustomField < Base
      api_path "customfield"
      model_class Models::CustomField

      class << self
        def types
          client.get("#{api_path}/types.json")
        end

        def reorder(...)
          new(client).reorder(...)
        end
      end

      def types
        client.get("#{api_path}/types.json")
      end

      def reorder(ids:, target:, before: nil)
        client.post("#{api_path}/reorder.json", api_params(ids: csv(ids), target: target, before: before))
      end
    end
  end
end
