# frozen_string_literal: true

module Cashctrl
  module Resources
    class FiscalPeriod < Base
      api_path "fiscalperiod"
      model_class Models::FiscalPeriod

      class << self
        def current
          list.find(&:is_current)
        end

        def result(id:)
          client.get("#{api_path}/result", id: id)
        end

        def depreciations(id:)
          client.get("#{api_path}/depreciations.json", id: id)
        end

        def exchangediff(id:)
          client.get("#{api_path}/exchangediff.json", id: id)
        end

        def switch(id:)
          client.post("#{api_path}/switch.json", id: id)
        end

        def book_depreciations(id:)
          client.post("#{api_path}/bookdepreciations.json", id: id)
        end

        def book_exchangediff(id:)
          client.post("#{api_path}/bookexchangediff.json", id: id)
        end

        def complete(id:)
          client.post("#{api_path}/complete.json", id: id)
        end

        def reopen(id:)
          client.post("#{api_path}/reopen.json", id: id)
        end

        def complete_months(id:, months:)
          months_param = Array(months).join(",")
          client.post("#{api_path}/complete_months.json", id: id, months: months_param)
        end

        def reopen_months(id:, months:)
          months_param = Array(months).join(",")
          client.post("#{api_path}/reopen_months.json", id: id, months: months_param)
        end
      end

      def current
        list.find(&:is_current)
      end

      def result(id:)
        client.get("#{api_path}/result", id: id)
      end

      def depreciations(id:)
        client.get("#{api_path}/depreciations.json", id: id)
      end

      def exchangediff(id:)
        client.get("#{api_path}/exchangediff.json", id: id)
      end

      def switch(id:)
        client.post("#{api_path}/switch.json", id: id)
      end

      def book_depreciations(id:)
        client.post("#{api_path}/bookdepreciations.json", id: id)
      end

      def book_exchangediff(id:)
        client.post("#{api_path}/bookexchangediff.json", id: id)
      end

      def complete(id:)
        client.post("#{api_path}/complete.json", id: id)
      end

      def reopen(id:)
        client.post("#{api_path}/reopen.json", id: id)
      end

      def complete_months(id:, months:)
        months_param = Array(months).join(",")
        client.post("#{api_path}/complete_months.json", id: id, months: months_param)
      end

      def reopen_months(id:, months:)
        months_param = Array(months).join(",")
        client.post("#{api_path}/reopen_months.json", id: id, months: months_param)
      end
    end
  end
end
