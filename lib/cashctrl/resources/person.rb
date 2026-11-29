# frozen_string_literal: true

module CashCtrl
  module Resources
    class Person < Base
      api_path "person"
      model_class Models::Person

      class << self
        def categorize(ids:, target:)
          ids_param = Array(ids).join(",")
          client.post("#{api_path}/categorize.json", ids: ids_param, target: target)
        end

        def update_attachments(id:, file_ids:)
          file_ids_param = Array(file_ids).join(",")
          client.post("#{api_path}/update_attachments.json", id: id, fileIds: file_ids_param)
        end

        def list_vcf(**params)
          client.get_raw("#{api_path}/list.vcf", params)
        end
      end

      def categorize(ids:, target:)
        ids_param = Array(ids).join(",")
        client.post("#{api_path}/categorize.json", ids: ids_param, target: target)
      end

      def update_attachments(id:, file_ids:)
        file_ids_param = Array(file_ids).join(",")
        client.post("#{api_path}/update_attachments.json", id: id, fileIds: file_ids_param)
      end

      def list_vcf(**params)
        client.get_raw("#{api_path}/list.vcf", params)
      end
    end
  end
end
