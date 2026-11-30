# frozen_string_literal: true

module CashCtrl
  module Resources
    class Report < Base
      api_path "report"
      model_class Models::Report

      def list
        raise NotImplementedError, "Report does not support list, use tree instead"
      end

      def read(id:)
        raise NotImplementedError, "Report does not support read"
      end

      def create(**params)
        raise NotImplementedError, "Report does not support create"
      end

      def update(*, **)
        raise NotImplementedError, "Report does not support update"
      end

      def delete(*)
        raise NotImplementedError, "Report does not support delete"
      end

      def tree
        tree_collection(client.get("#{api_path}/tree.json"))
      end
    end
  end
end
