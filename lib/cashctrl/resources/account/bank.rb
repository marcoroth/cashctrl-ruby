# frozen_string_literal: true

module CashCtrl
  module Resources
    class Account
      class Bank < Base
        api_path "account/bank"
        model_class Models::Bank

        class << self
          def update_attachments(id:, file_ids:)
            file_ids_param = Array(file_ids).join(",")
            client.post("#{api_path}/update_attachments.json", id: id, fileIds: file_ids_param)
          end
        end

        def update_attachments(id:, file_ids:)
          file_ids_param = Array(file_ids).join(",")
          client.post("#{api_path}/update_attachments.json", id: id, fileIds: file_ids_param)
        end
      end
    end
  end
end
