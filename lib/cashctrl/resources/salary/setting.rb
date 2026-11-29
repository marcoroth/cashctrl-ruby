# frozen_string_literal: true

module CashCtrl
  module Resources
    module Salary
      class Setting < Base
        api_path "salary/setting"
        model_class Models::SalarySetting
      end
    end
  end
end
