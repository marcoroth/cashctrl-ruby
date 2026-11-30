# frozen_string_literal: true

module CashCtrl
  module Resources
    module Salary
      class Certificate
        class Template < Base
          api_path "salary/certificate/template"
          model_class Models::CertificateTemplate

          def tree
            tree_collection(client.get("#{api_path}/tree.json"))
          end
        end
      end
    end
  end
end
