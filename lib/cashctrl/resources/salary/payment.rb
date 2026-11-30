# frozen_string_literal: true

module CashCtrl
  module Resources
    module Salary
      class Payment < Base
        api_path "salary/payment"
        model_class Models::SalaryPayment

        class << self
          def list
            raise NotImplementedError, "Salary::Payment does not support list"
          end

          def read(id:)
            raise NotImplementedError, "Salary::Payment does not support read"
          end

          def update(id:, **params)
            raise NotImplementedError, "Salary::Payment does not support update"
          end

          def delete(ids:)
            raise NotImplementedError, "Salary::Payment does not support delete"
          end

          def download(...)
            new(client).download(...)
          end
        end

        def list
          raise NotImplementedError, "Salary::Payment does not support list"
        end

        def read(id:)
          raise NotImplementedError, "Salary::Payment does not support read"
        end

        def update(id:, **params)
          raise NotImplementedError, "Salary::Payment does not support update"
        end

        def delete(ids:)
          raise NotImplementedError, "Salary::Payment does not support delete"
        end

        def download(statement_ids:, date:, amount: nil, is_combine: nil, status_id: nil, type: nil)
          params = api_params(
            statement_ids: csv(statement_ids), date: date, amount: amount, is_combine: is_combine,
            status_id: status_id, type: type
          )
          client.get_raw("#{api_path}/download", params)
        end
      end
    end
  end
end
