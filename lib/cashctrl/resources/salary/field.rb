# frozen_string_literal: true

module Cashctrl
  module Resources
    module Salary
      class Field < Base
        api_path "salary/field"
        model_class Models::SalaryField

        class << self
          def create(**params)
            raise NotImplementedError, "Salary::Field does not support create"
          end

          def update(id:, **params)
            raise NotImplementedError, "Salary::Field does not support update"
          end

          def delete(ids:)
            raise NotImplementedError, "Salary::Field does not support delete"
          end
        end

        def create(**params)
          raise NotImplementedError, "Salary::Field does not support create"
        end

        def update(id:, **params)
          raise NotImplementedError, "Salary::Field does not support update"
        end

        def delete(ids:)
          raise NotImplementedError, "Salary::Field does not support delete"
        end
      end
    end
  end
end
