# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class OrderItem < Resource
      attribute :account_id, type: :integer
      attribute :tax_id, type: :integer
      attribute :unit_id, type: :integer
      attribute :name, type: :string
      attribute :description, type: :string
      attribute :article_nr, type: :string
      attribute :quantity, type: :decimal
      attribute :unit_price, type: :decimal
      attribute :discount_percentage, type: :decimal
      attribute :type, type: :string
      belongs_to :account, resource: "Account"
      belongs_to :tax, resource: "Tax"
      belongs_to :unit, resource: "Inventory::Unit"
    end
  end
end
