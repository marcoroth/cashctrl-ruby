# frozen_string_literal: true

module CashCtrl
  module Resources
    class Report < Base
      api_path "report"
      model_class Models::Report

      def self.list
        raise NotImplementedError, "Report does not support list, use tree instead"
      end

      def self.read(id:)
        raise NotImplementedError, "Report does not support read"
      end

      def self.create(**params)
        raise NotImplementedError, "Report does not support create"
      end

      def self.update(id:, **params)
        raise NotImplementedError, "Report does not support update"
      end

      def self.delete(ids:)
        raise NotImplementedError, "Report does not support delete"
      end

      def self.tree
        client.get("#{api_path}/tree.json")
      end

      def list
        raise NotImplementedError, "Report does not support list, use tree instead"
      end

      def read(id:)
        raise NotImplementedError, "Report does not support read"
      end

      def create(**params)
        raise NotImplementedError, "Report does not support create"
      end

      def update(id:, **params)
        raise NotImplementedError, "Report does not support update"
      end

      def delete(ids:)
        raise NotImplementedError, "Report does not support delete"
      end

      def tree
        client.get("#{api_path}/tree.json")
      end
    end
  end
end
