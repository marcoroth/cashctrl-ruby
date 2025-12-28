# frozen_string_literal: true

module Cashctrl
  module Resources
    class Order
      class BookEntry < Base
        api_path "order/bookentry"
        model_class Models::OrderBookEntry
      end
    end
  end
end
