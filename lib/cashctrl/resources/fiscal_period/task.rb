# frozen_string_literal: true

module CashCtrl
  module Resources
    class FiscalPeriod
      class Task < Base
        api_path "fiscalperiod/task"
        model_class Models::FiscalPeriodTask

        def self.read(id:)
          raise NotImplementedError, "FiscalPeriod::Task does not support read"
        end

        def self.update(id:, **params)
          raise NotImplementedError, "FiscalPeriod::Task does not support update"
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
