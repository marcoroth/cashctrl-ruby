# frozen_string_literal: true

module CashCtrl
  module Resources
    class ImportSession < Base
      class << self
        def list
          raise NotImplementedError, "#{name} does not support list"
        end

        def read(id:)
          raise NotImplementedError, "#{name} does not support read"
        end

        def update(id:, **params)
          raise NotImplementedError, "#{name} does not support update"
        end

        def delete(ids:)
          raise NotImplementedError, "#{name} does not support delete"
        end

        def create(...)
          new(client).create(...)
        end

        def mapping(...)
          new(client).mapping(...)
        end

        def mapping_combo
          new(client).mapping_combo
        end

        def preview(...)
          new(client).preview(...)
        end

        def execute(...)
          new(client).execute(...)
        end
      end

      def list
        raise NotImplementedError, "#{self.class.name} does not support list"
      end

      def read(id:)
        raise NotImplementedError, "#{self.class.name} does not support read"
      end

      def update(id:, **params)
        raise NotImplementedError, "#{self.class.name} does not support update"
      end

      def delete(ids:)
        raise NotImplementedError, "#{self.class.name} does not support delete"
      end

      def create(file_id:, category_id: nil)
        client.post("#{api_path}/create.json", api_params(file_id: file_id, category_id: category_id))
      end

      def mapping(id:, mapping:)
        client.post("#{api_path}/mapping.json", id: id, mapping: mapping)
      end

      def mapping_combo
        client.get("#{api_path}/mapping_combo.json")
      end

      def preview(id:)
        client.get("#{api_path}/preview.json", id: id)
      end

      def execute(id:, indexes: nil)
        client.post("#{api_path}/execute.json", api_params(id: id, indexes: indexes && csv(indexes)))
      end
    end
  end
end
