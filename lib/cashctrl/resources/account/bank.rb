# frozen_string_literal: true

module CashCtrl
  module Resources
    class Account
      class Bank < Base
        include Attachments

        api_path "account/bank"
        model_class Models::Bank
      end
    end
  end
end
