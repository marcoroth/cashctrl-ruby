# frozen_string_literal: true

module Cashctrl
  module Resources
    module Salary
      class Sum < Base
        api_path "salary/sum"
        model_class Models::SalarySum
      end
    end
  end
end
