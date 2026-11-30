# frozen_string_literal: true

module CashCtrl
  module Resources
    class CustomField
      class Group < Base
        api_path "customfield/group"
        model_class Models::CustomFieldGroup

        def self.reorder(...)
          new(client).reorder(...)
        end

        def reorder(ids:, target:, before: nil)
          client.post("#{api_path}/reorder.json", api_params(ids: csv(ids), target: target, before: before))
        end
      end
    end
  end
end
