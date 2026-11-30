# frozen_string_literal: true

module CashCtrl
  module Resources
    class Organization < Base
      api_path "domain/current"

      class << self
        def logo
          new(client).logo
        end
      end

      def logo
        client.get_raw("#{api_path}/logo")
      end
    end
  end
end
