# frozen_string_literal: true

module CashCtrl
  module Resources
    class Text < Base
      api_path "text"
      model_class Models::Text
    end
  end
end
