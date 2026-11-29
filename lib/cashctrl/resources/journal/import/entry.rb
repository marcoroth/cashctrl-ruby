# frozen_string_literal: true

module CashCtrl
  module Resources
    class Journal
      class Import
        class Entry < Base
          api_path "journal/import/entry"
          model_class Models::JournalImportEntry

          class << self
            def create(**params)
              raise NotImplementedError, "Journal::Import::Entry does not support create"
            end

            def restore(ids:)
              ids_param = Array(ids).join(",")
              client.post("#{api_path}/restore.json", ids: ids_param)
            end

            def confirm(ids:)
              ids_param = Array(ids).join(",")
              client.post("#{api_path}/confirm.json", ids: ids_param)
            end

            def unconfirm(ids:)
              ids_param = Array(ids).join(",")
              client.post("#{api_path}/unconfirm.json", ids: ids_param)
            end
          end

          def create(**params)
            raise NotImplementedError, "Journal::Import::Entry does not support create"
          end

          def restore(ids:)
            ids_param = Array(ids).join(",")
            client.post("#{api_path}/restore.json", ids: ids_param)
          end

          def confirm(ids:)
            ids_param = Array(ids).join(",")
            client.post("#{api_path}/confirm.json", ids: ids_param)
          end

          def unconfirm(ids:)
            ids_param = Array(ids).join(",")
            client.post("#{api_path}/unconfirm.json", ids: ids_param)
          end
        end
      end
    end
  end
end
