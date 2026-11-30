# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class JournalItem < Resource
      attribute :account_id, type: :integer
      attribute :debit, type: :decimal
      attribute :credit, type: :decimal
      attribute :description, type: :string
      attribute :tax_id, type: :integer
      attribute :associate_id, type: :integer
      attribute :amount, type: :decimal, readonly: true
      belongs_to :account, resource: "Account"
      belongs_to :tax, resource: "Tax"
      belongs_to :associate, resource: "Person"
    end
  end
end
