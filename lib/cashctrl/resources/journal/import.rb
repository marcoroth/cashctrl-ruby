# frozen_string_literal: true

module CashCtrl
  module Resources
    class Journal
      class Import < Base
        api_path "journal/import"
        model_class Models::JournalImport

        def self.execute(id:)
          client.post("#{api_path}/execute.json", id: id)
        end

        def execute(id:)
          client.post("#{api_path}/execute.json", id: id)
        end
      end
    end
  end
end
