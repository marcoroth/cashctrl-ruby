# frozen_string_literal: true

module CashCtrl
  module Resources
    class CustomField
      class Group < Base
        api_path "customfield/group"
        model_class Models::CustomFieldGroup

        class << self
          def reorder(ids:)
            ids_param = Array(ids).join(",")
            client.post("#{api_path}/reorder.json", ids: ids_param)
          end
        end

        def reorder(ids:)
          ids_param = Array(ids).join(",")
          client.post("#{api_path}/reorder.json", ids: ids_param)
        end
      end
    end
  end
end
