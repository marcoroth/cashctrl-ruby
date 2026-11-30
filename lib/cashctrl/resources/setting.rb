# frozen_string_literal: true

module CashCtrl
  module Resources
    class Setting < Base
      api_path "setting"
      model_class Models::Setting

      def self.list
        raise NotImplementedError, "Setting does not support list, use read instead"
      end

      def self.read
        client.get("#{api_path}/read.json")
      end

      def self.get(name:)
        client.get("#{api_path}/get", name: name)
      end

      def self.update(...)
        new(client).update(...)
      end

      def self.create(**params)
        raise NotImplementedError, "Setting does not support create, use update instead"
      end

      def self.delete(ids:)
        raise NotImplementedError, "Setting does not support delete"
      end

      def list
        raise NotImplementedError, "Setting does not support list, use read instead"
      end

      def read
        client.get("#{api_path}/read.json")
      end

      def get(name:)
        client.get("#{api_path}/get", name: name)
      end

      def update(**settings)
        client.post("#{api_path}/update.json", settings)
      end

      def create(**params)
        raise NotImplementedError, "Setting does not support create, use update instead"
      end

      def delete(ids:)
        raise NotImplementedError, "Setting does not support delete"
      end
    end
  end
end
