# frozen_string_literal: true

module Cashctrl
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

          def download(ids:)
            ids_param = Array(ids).join(",")
            client.get_raw("#{api_path}/download", ids: ids_param)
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

        def download(ids:)
          ids_param = Array(ids).join(",")
          client.get_raw("#{api_path}/download", ids: ids_param)
        end
      end
    end
  end
end
