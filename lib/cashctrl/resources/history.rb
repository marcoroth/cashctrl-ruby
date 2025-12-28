# frozen_string_literal: true

module Cashctrl
  module Resources
    class History < Base
      api_path "history"
      model_class Models::History

      class << self
        def create(**params)
          raise NotImplementedError, "History does not support create"
        end

        def update(id:, **params)
          raise NotImplementedError, "History does not support update"
        end

        def delete(ids:)
          raise NotImplementedError, "History does not support delete"
        end

        def read(id:)
          raise NotImplementedError, "History does not support read"
        end
      end

      def create(**params)
        raise NotImplementedError, "History does not support create"
      end

      def update(id:, **params)
        raise NotImplementedError, "History does not support update"
      end

      def delete(ids:)
        raise NotImplementedError, "History does not support delete"
      end

      def read(id:)
        raise NotImplementedError, "History does not support read"
      end
    end
  end
end
