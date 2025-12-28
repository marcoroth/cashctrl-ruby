# frozen_string_literal: true

module Cashctrl
  module Resources
    class FiscalPeriod
      class Task < Base
        api_path "fiscalperiod/task"
        model_class Models::FiscalPeriodTask

        class << self
          def read(id:)
            raise NotImplementedError, "FiscalPeriod::Task does not support read"
          end

          def update(id:, **params)
            raise NotImplementedError, "FiscalPeriod::Task does not support update"
          end
        end

        def read(id:)
          raise NotImplementedError, "FiscalPeriod::Task does not support read"
        end

        def update(id:, **params)
          raise NotImplementedError, "FiscalPeriod::Task does not support update"
        end
      end
    end
  end
end
