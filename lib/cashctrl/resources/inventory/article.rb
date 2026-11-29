# frozen_string_literal: true

module CashCtrl
  module Resources
    module Inventory
      class Article < Base
        api_path "inventory/article"
        model_class Models::Article

        class << self
          def categorize(ids:, target:)
            ids_param = Array(ids).join(",")
            client.post("#{api_path}/categorize.json", ids: ids_param, target: target)
          end

          def update_attachments(id:, file_ids:)
            file_ids_param = Array(file_ids).join(",")
            client.post("#{api_path}/update_attachments.json", id: id, fileIds: file_ids_param)
          end
        end

        def categorize(ids:, target:)
          ids_param = Array(ids).join(",")
          client.post("#{api_path}/categorize.json", ids: ids_param, target: target)
        end

        def update_attachments(id:, file_ids:)
          file_ids_param = Array(file_ids).join(",")
          client.post("#{api_path}/update_attachments.json", id: id, fileIds: file_ids_param)
        end
      end
    end
  end
end
