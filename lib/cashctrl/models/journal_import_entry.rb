# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class JournalImportEntry < Resource
      attribute :import_id, type: :integer
      attribute :date, type: :date
      attribute :amount, type: :decimal
      attribute :description, type: :string
      attribute :reference, type: :string
      attribute :balance, type: :decimal
      attribute :debit_id, type: :integer
      attribute :credit_id, type: :integer
      attribute :is_booked, type: :boolean, readonly: true
      attribute :is_duplicate, type: :boolean, readonly: true
    end
  end
end
