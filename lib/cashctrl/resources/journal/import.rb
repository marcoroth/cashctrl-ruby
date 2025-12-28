# frozen_string_literal: true

module Cashctrl
  module Resources
    class Journal
      class Import < Base
        api_path "journal/import"
        model_class Models::JournalImport

        class << self
          def execute(id:)
            client.post("#{api_path}/execute.json", id: id)
          end
        end

        def execute(id:)
          client.post("#{api_path}/execute.json", id: id)
        end
      end
    end
  end
end
