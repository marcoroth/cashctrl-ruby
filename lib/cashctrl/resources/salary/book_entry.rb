# frozen_string_literal: true

module CashCtrl
  module Resources
    module Salary
      class BookEntry < Base
        api_path "salary/bookentry"
        model_class Models::SalaryBookEntry
      end
    end
  end
end
