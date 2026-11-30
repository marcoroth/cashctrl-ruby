# frozen_string_literal: true

module CashCtrl
  module Resources
    class Account
      class CostCenter < Base
        include Attachments

        api_path "account/costcenter"
        model_class Models::CostCenter

        def balance(id:, date: nil)
          params = { id: id }
          params[:date] = date if date
          result = client.get_raw("#{api_path}/balance", params)
          BigDecimal(result.to_s)
        end

        def categorize(ids:, target:)
          ids_param = Array(ids).join(",")
          client.post("#{api_path}/categorize.json", ids: ids_param, target: target)
        end
      end
    end
  end
end
