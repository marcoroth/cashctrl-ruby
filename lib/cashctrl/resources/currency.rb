# frozen_string_literal: true

module CashCtrl
  module Resources
    class Currency < Base
      api_path "currency"
      model_class Models::Currency

      class << self
        def exchange_rate(from:, to:, date: nil)
          params = { from: from, to: to }
          params[:date] = date if date
          result = client.get_raw("#{api_path}/exchangerate", params)
          BigDecimal(result.to_s)
        end
      end

      def exchange_rate(from:, to:, date: nil)
        params = { from: from, to: to }
        params[:date] = date if date
        result = client.get_raw("#{api_path}/exchangerate", params)
        BigDecimal(result.to_s)
      end
    end
  end
end
