# frozen_string_literal: true

module Cashctrl
  module Resources
    module Salary
      class Layout < Base
        api_path "salary/layout"
        model_class Models::SalaryLayout
      end
    end
  end
end
