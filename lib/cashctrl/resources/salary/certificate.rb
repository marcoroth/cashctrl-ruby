# frozen_string_literal: true

module CashCtrl
  module Resources
    module Salary
      class Certificate < Base
        api_path "salary/certificate"
        model_class Models::SalaryCertificate

        def self.create(**params)
          raise NotImplementedError, "Salary::Certificate does not support create"
        end

        def self.delete(ids:)
          raise NotImplementedError, "Salary::Certificate does not support delete"
        end

        def create(**params)
          raise NotImplementedError, "Salary::Certificate does not support create"
        end

        def delete(ids:)
          raise NotImplementedError, "Salary::Certificate does not support delete"
        end
      end
    end
  end
end
