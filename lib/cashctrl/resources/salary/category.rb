# frozen_string_literal: true

module Cashctrl
  module Resources
    module Salary
      class Category < Base
        api_path "salary/category"
        model_class Models::Category

        class << self
          def tree
            client.get("#{api_path}/tree.json")
          end
        end

        def tree
          client.get("#{api_path}/tree.json")
        end
      end
    end
  end
end
