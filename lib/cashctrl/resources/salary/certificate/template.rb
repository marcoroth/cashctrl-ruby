# frozen_string_literal: true

module CashCtrl
  module Resources
    module Salary
      class Certificate
        class Template < Base
          api_path "salary/certificate/template"
          model_class Models::CertificateTemplate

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
end
