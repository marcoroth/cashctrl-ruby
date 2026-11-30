# frozen_string_literal: true

module CashCtrl
  module Resources
    class Organization < Base
      api_path "domain/current"

      def self.logo
        new(client).logo
      end

      def logo
        client.get_raw("#{api_path}/logo")
      end
    end
  end
end
