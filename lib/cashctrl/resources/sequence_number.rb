# frozen_string_literal: true

module CashCtrl
  module Resources
    class SequenceNumber < Base
      api_path "sequencenumber"
      model_class Models::SequenceNumber

      class << self
        def get(id:)
          client.get("#{api_path}/get", id: id)
        end
      end

      def get(id:)
        client.get("#{api_path}/get", id: id)
      end
    end
  end
end
