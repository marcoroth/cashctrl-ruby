# frozen_string_literal: true

module CashCtrl
  module Resources
    class Journal < Base
      include Attachments

      api_path "journal"
      model_class Models::Journal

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

      def record_attributes(record)
        attributes = super
        attributes.delete("items") if Array(record.items).empty?
        attributes
      end

      def normalize_attributes(attributes)
        attributes = attributes.transform_keys(&:to_sym)
        debit = attributes.delete(:debit)
        credit = attributes.delete(:credit)
        attributes[:debit_id] = resolve_account_id(debit) if debit
        attributes[:credit_id] = resolve_account_id(credit) if credit
        attributes
      end

      def resolve_account_id(account)
        case account
        when Integer
          account
        when Models::Account
          account.id
        when String
          Account.with_client(client).find_by_number(account)&.id || raise(ArgumentError, "Account not found: #{account}")
        else
          raise ArgumentError, "Invalid account: #{account.inspect}. Expected Integer, Account, or account number String."
        end
      end
    end
  end
end
