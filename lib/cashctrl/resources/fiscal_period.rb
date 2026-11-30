# frozen_string_literal: true

module CashCtrl
  module Resources
    class FiscalPeriod < Base
      api_path "fiscalperiod"
      model_class Models::FiscalPeriod

      def current
        list.find(&:is_current)
      end

      def result(id:)
        client.get("#{api_path}/result", id: id)
      end

      def depreciations(id:)
        client.get("#{api_path}/depreciations.json", id: id)
      end

      def exchangediff(id: nil, date: nil)
        client.get("#{api_path}/exchangediff.json", api_params(id: id, date: date))
      end

      def switch(id:)
        client.post("#{api_path}/switch.json", id: id)
      end

      def book_depreciations(id:, depreciation:)
        client.post("#{api_path}/bookdepreciations.json", id: id, depreciation: csv(depreciation))
      end

      def book_exchangediff(exchange_diff:, id: nil, date: nil)
        client.post("#{api_path}/bookexchangediff.json", api_params(exchange_diff: exchange_diff, id: id, date: date))
      end

      def complete(id:, is_salary: nil)
        client.post("#{api_path}/complete.json", api_params(id: id, is_salary: is_salary))
      end

      def reopen(id:, is_salary: nil)
        client.post("#{api_path}/reopen.json", api_params(id: id, is_salary: is_salary))
      end

      def complete_months(id:, months: nil, is_salary: nil)
        client.post("#{api_path}/complete_months.json", api_params(id: id, months: months, is_salary: is_salary))
      end

      def reopen_months(id:, months: nil, is_salary: nil)
        client.get("#{api_path}/reopen_months.json", api_params(id: id, months: months, is_salary: is_salary))
      end
    end
  end
end
