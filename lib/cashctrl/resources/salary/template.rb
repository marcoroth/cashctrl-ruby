# frozen_string_literal: true

module CashCtrl
  module Resources
    module Salary
      class Template < Base
        api_path "salary/template"
        model_class Models::SalaryTemplate

        def self.tree
          client.get("#{api_path}/tree.json")
        end

        def tree
          client.get("#{api_path}/tree.json")
        end
      end
    end
  end
end
