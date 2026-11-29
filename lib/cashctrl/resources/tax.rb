# frozen_string_literal: true

module CashCtrl
  module Resources
    class Tax < Base
      api_path "tax"
      model_class Models::Tax
    end
  end
end
