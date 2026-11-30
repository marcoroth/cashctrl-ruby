# frozen_string_literal: true

module CashCtrl
  module Resources
    module Salary
      class Type < Base
        api_path "salary/type"
        model_class Models::SalaryType

        def self.categorize(ids:, target:)
          ids_param = Array(ids).join(",")
          client.post("#{api_path}/categorize.json", ids: ids_param, target: target)
        end

        def categorize(ids:, target:)
          ids_param = Array(ids).join(",")
          client.post("#{api_path}/categorize.json", ids: ids_param, target: target)
        end
      end
    end
  end
end
