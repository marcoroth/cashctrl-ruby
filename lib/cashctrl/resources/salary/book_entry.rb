# frozen_string_literal: true

module Cashctrl
  module Resources
    module Salary
      class BookEntry < Base
        api_path "salary/bookentry"
        model_class Models::SalaryBookEntry
      end
    end
  end
end
