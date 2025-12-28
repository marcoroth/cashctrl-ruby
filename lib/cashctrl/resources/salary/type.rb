# frozen_string_literal: true

module Cashctrl
  module Resources
    module Salary
      class Type < Base
        api_path "salary/type"
        model_class Models::SalaryType

        class << self
          def categorize(ids:, target:)
            ids_param = Array(ids).join(",")
            client.post("#{api_path}/categorize.json", ids: ids_param, target: target)
          end
        end

        def categorize(ids:, target:)
          ids_param = Array(ids).join(",")
          client.post("#{api_path}/categorize.json", ids: ids_param, target: target)
        end
      end
    end
  end
end
