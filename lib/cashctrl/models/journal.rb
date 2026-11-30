# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class Journal < Resource
      attribute :debit_id, type: :integer
      attribute :debit_name, type: :string, readonly: true
      attribute :credit_id, type: :integer
      attribute :credit_name, type: :string, readonly: true
      attribute :associate_id, type: :integer
      attribute :associate_name, type: :string, readonly: true
      attribute :tax_id, type: :integer
      attribute :tax_name, type: :string, readonly: true
      attribute :order_id, type: :integer, readonly: true
      attribute :order_book_entry_id, type: :integer, readonly: true
      attribute :salary_book_entry_id, type: :integer, readonly: true
      attribute :statement_id, type: :integer, readonly: true
      attribute :inventory_id, type: :integer, readonly: true
      attribute :import_entry_id, type: :integer, readonly: true
      attribute :type, type: :string, readonly: true
      attribute :date_added, type: :date
      attribute :title, type: :string
      attribute :custom, type: :string
      attribute :notes, type: :string
      attribute :reference, type: :string
      attribute :amount, type: :decimal
      attribute :items, type: :json
      attribute :currency_id, type: :integer
      attribute :currency_rate, type: :decimal
      attribute :currency_code, type: :string, readonly: true
      attribute :account_id, type: :integer
      attribute :account_currency_id, type: :integer, readonly: true
      attribute :account_class, type: :string, readonly: true
      attribute :balance, type: :decimal, readonly: true
      attribute :name_singular, type: :string, readonly: true
      attribute :order_type, type: :string, readonly: true
      attribute :items_count, type: :integer, readonly: true
      attribute :recurrence, type: :string
      attribute :start_date, type: :date
      attribute :end_date, type: :date
      attribute :days_before, type: :integer
      attribute :notify_type, type: :string
      attribute :notify_person_id, type: :integer
      attribute :notify_user_id, type: :integer
      attribute :notify_email, type: :string
      attribute :attachment_count, type: :integer, readonly: true
      attribute :allocation_count, type: :integer, readonly: true
      attribute :cost_center_ids, type: :string
      attribute :cost_center_numbers, type: :string, readonly: true
      attribute :imported, type: :datetime, readonly: true
      attribute :imported_by, type: :string, readonly: true
      attribute :is_recurring, type: :boolean, readonly: true
      belongs_to :debit, resource: "Account"
      belongs_to :credit, resource: "Account"
      belongs_to :associate, resource: "Person"
      belongs_to :tax, resource: "Tax"
      belongs_to :currency, resource: "Currency"
      belongs_to :order, resource: "Order"
      nested :items, model: "JournalItem"
      nested :attachments, model: "Attachment"
    end
  end
end
