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

        def reorder(ids:)
          ids_param = Array(ids).join(",")
          client.post("#{api_path}/reorder.json", ids: ids_param)
        end
      end

      def types
        client.get("#{api_path}/types.json")
      end

      def reorder(ids:)
        ids_param = Array(ids).join(",")
        client.post("#{api_path}/reorder.json", ids: ids_param)
      end
    end
  end
end
