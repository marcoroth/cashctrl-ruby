# frozen_string_literal: true

module CashCtrl
  module Resources
    module Salary
      class Status < Base
        api_path "salary/status"
        model_class Models::SalaryStatus

        class << self
          def reorder(ids:)
            ids_param = Array(ids).join(",")
            client.post("#{api_path}/reorder.json", ids: ids_param)
          end
        end

        def reorder(ids:)
          ids_param = Array(ids).join(",")
          client.post("#{api_path}/reorder.json", ids: ids_param)
        end
      end
    end
  end
end
