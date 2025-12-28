# frozen_string_literal: true

module Cashctrl
  module Resources
    class Person
      class Category < Base
        api_path "person/category"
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
