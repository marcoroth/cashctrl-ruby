# frozen_string_literal: true

module CashCtrl
  module Resources
    module Salary
      class Status < Base
        api_path "salary/status"
        model_class Models::SalaryStatus

        class << self
          def reorder(...)
            new(client).reorder(...)
          end
        end

        def reorder(ids:, target:, before: nil)
          client.post("#{api_path}/reorder.json", api_params(ids: csv(ids), target: target, before: before))
        end
      end
    end
  end
end
