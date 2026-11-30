# frozen_string_literal: true

module CashCtrl
  module Resources
    class Journal < Base
      api_path "journal"
      model_class Models::Journal

      class << self
        def create(debit: nil, credit: nil, **params)
          params[:debitId] = resolve_account_id(debit) if debit
          params[:creditId] = resolve_account_id(credit) if credit

          super(**params)
        end

        def update_attachments(id:, file_ids:)
          file_ids_param = Array(file_ids).join(",")
          client.post("#{api_path}/update_attachments.json", id: id, fileIds: file_ids_param)
        end

        def add_attachments(id:, file_ids:)
          new(client).add_attachments(id: id, file_ids: file_ids)
        end

        def update_recurrence(id:, recurrence: nil, start_date: nil, end_date: nil, days_before: nil,
                              notify_type: nil, notify_person_id: nil, notify_user_id: nil, notify_email: nil)
          params = { id: id }
          params[:recurrence] = recurrence if recurrence
          params[:startDate] = start_date if start_date
          params[:endDate] = end_date if end_date
          params[:daysBefore] = days_before if days_before
          params[:notifyType] = notify_type if notify_type
          params[:notifyPersonId] = notify_person_id if notify_person_id
          params[:notifyUserId] = notify_user_id if notify_user_id
          params[:notifyEmail] = notify_email if notify_email
          client.post("#{api_path}/update_recurrence.json", params)
        end

        private

        def resolve_account_id(account)
          case account
          when Integer
            account
          when Models::Account
            account.id
          when String
            Account.find_by_number(account)&.id || raise(ArgumentError, "Account not found: #{account}")
          else
            raise ArgumentError, "Invalid account: #{account.inspect}. Expected Integer, Account, or account number String."
          end
        end
      end

      def create(debit: nil, credit: nil, **params)
        params[:debitId] = resolve_account_id(debit) if debit
        params[:creditId] = resolve_account_id(credit) if credit

        super(**params)
      end

      def update_attachments(id:, file_ids:)
        file_ids_param = Array(file_ids).join(",")
        client.post("#{api_path}/update_attachments.json", id: id, fileIds: file_ids_param)
      end

      def add_attachments(id:, file_ids:)
        response = client.get("#{api_path}/read.json", id: id)
        existing = Array(response.dig("data", "attachments")).map { |attachment| attachment["fileId"] }

        update_attachments(id: id, file_ids: (existing + Array(file_ids)).uniq)
      end

      def update_recurrence(id:, recurrence: nil, start_date: nil, end_date: nil, days_before: nil,
                            notify_type: nil, notify_person_id: nil, notify_user_id: nil, notify_email: nil)
        params = { id: id }
        params[:recurrence] = recurrence if recurrence
        params[:startDate] = start_date if start_date
        params[:endDate] = end_date if end_date
        params[:daysBefore] = days_before if days_before
        params[:notifyType] = notify_type if notify_type
        params[:notifyPersonId] = notify_person_id if notify_person_id
        params[:notifyUserId] = notify_user_id if notify_user_id
        params[:notifyEmail] = notify_email if notify_email
        client.post("#{api_path}/update_recurrence.json", params)
      end

      private

      def resolve_account_id(account)
        case account
        when Integer
          account
        when Models::Account
          account.id
        when String
          Account.new(client).find_by_number(account)&.id || raise(ArgumentError, "Account not found: #{account}")
        else
          raise ArgumentError, "Invalid account: #{account.inspect}. Expected Integer, Account, or account number String."
        end
      end
    end
  end
end
