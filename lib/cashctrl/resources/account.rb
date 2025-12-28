# frozen_string_literal: true

module Cashctrl
  module Resources
    class Account < Base
      api_path "account"
      model_class Models::Account

      class << self
        def find_by_number(number)
          list.find { |account| account.number == number }
        end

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

        def update_attachments(id:, file_ids:)
          file_ids_param = Array(file_ids).join(",")
          client.post("#{api_path}/update_attachments.json", id: id, fileIds: file_ids_param)
        end
      end

      def find_by_number(number)
        list.find { |account| account.number == number }
      end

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

      def update_attachments(id:, file_ids:)
        file_ids_param = Array(file_ids).join(",")
        client.post("#{api_path}/update_attachments.json", id: id, fileIds: file_ids_param)
      end
    end
  end
end
