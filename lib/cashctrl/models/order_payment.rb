# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class OrderPayment < Resource
      attribute :order_id, type: :integer
      attribute :account_id, type: :integer
      attribute :account_name, type: :string, readonly: true
      attribute :date, type: :date
      attribute :amount, type: :decimal
      attribute :notes, type: :string
    end
  end
end
