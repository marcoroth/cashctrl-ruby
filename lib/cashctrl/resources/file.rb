# frozen_string_literal: true

module Cashctrl
  module Resources
    class CashctrlFile < Base
      api_path "file"
      model_class Models::File

      class << self
        def get(id:)
          client.get_raw("#{api_path}/get", id: id)
        end

        def prepare(mime_type:, name:)
          client.post("#{api_path}/prepare.json", mimeType: mime_type, name: name)
        end

        def persist(ids:)
          ids_param = Array(ids).join(",")
          client.post("#{api_path}/persist.json", ids: ids_param)
        end

        def categorize(ids:, target:)
          ids_param = Array(ids).join(",")
          client.post("#{api_path}/categorize.json", ids: ids_param, target: target)
        end

        def empty_archive
          client.post("#{api_path}/empty_archive.json")
        end

        def restore(ids:)
          ids_param = Array(ids).join(",")
          client.post("#{api_path}/restore.json", ids: ids_param)
        end
      end

      def get(id:)
        client.get_raw("#{api_path}/get", id: id)
      end

      def prepare(mime_type:, name:)
        client.post("#{api_path}/prepare.json", mimeType: mime_type, name: name)
      end

      def persist(ids:)
        ids_param = Array(ids).join(",")
        client.post("#{api_path}/persist.json", ids: ids_param)
      end

      def categorize(ids:, target:)
        ids_param = Array(ids).join(",")
        client.post("#{api_path}/categorize.json", ids: ids_param, target: target)
      end

      def empty_archive
        client.post("#{api_path}/empty_archive.json")
      end

      def restore(ids:)
        ids_param = Array(ids).join(",")
        client.post("#{api_path}/restore.json", ids: ids_param)
      end
    end
  end
end
