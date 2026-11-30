# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class Rounding < Resource
      attribute :name, type: :string
      attribute :account_id, type: :integer
      attribute :account_name, type: :string, readonly: true
      attribute :mode, type: :string
      attribute :value, type: :decimal
      belongs_to :account, resource: "Account"
    end
  end
end
