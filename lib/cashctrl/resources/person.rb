# frozen_string_literal: true

module CashCtrl
  module Resources
    class Person < Base
      include Attachments

      api_path "person"
      model_class Models::Person

      def categorize(ids:, target:)
        ids_param = Array(ids).join(",")
        client.post("#{api_path}/categorize.json", ids: ids_param, target: target)
      end

      def list_vcf(**params)
        client.get_raw("#{api_path}/list.vcf", api_params(**params))
      end
    end
  end
end
