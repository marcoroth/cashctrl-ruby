# frozen_string_literal: true

module CashCtrl
  module Resources
    class History < Base
      api_path "history"
      model_class Models::History

      def create(**params)
        raise NotImplementedError, "History does not support create"
      end

      def update(*, **)
        raise NotImplementedError, "History does not support update"
      end

      def delete(*)
        raise NotImplementedError, "History does not support delete"
      end

      def read(id:)
        raise NotImplementedError, "History does not support read"
      end
    end
  end
end
