# frozen_string_literal: true

module CashCtrl
  module Resources
    module Salary
      module Insurance
        class Type < Base
          api_path "salary/insurance/type"
          model_class Models::InsuranceType
        end
      end
    end
  end
end
