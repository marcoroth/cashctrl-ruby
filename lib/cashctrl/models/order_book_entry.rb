# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class OrderBookEntry < Resource
      attribute :order_id, type: :integer
      attribute :account_id, type: :integer
      attribute :account_name, type: :string, readonly: true
      attribute :tax_id, type: :integer
      attribute :tax_name, type: :string, readonly: true
      attribute :description, type: :string
      attribute :amount, type: :decimal
    end
  end
end
