# frozen_string_literal: true

module Cashctrl
  module Resources
    class Order
      class Layout < Base
        api_path "order/layout"
        model_class Models::OrderLayout
      end
    end
  end
end
