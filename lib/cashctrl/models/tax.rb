# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class Tax < Resource
      attribute :name, type: :string
      attribute :percentage, type: :decimal
      attribute :document_name, type: :string
      attribute :calc_type, type: :string
      attribute :account_id, type: :integer
      attribute :account_name, type: :string, readonly: true
      attribute :is_inactive, type: :boolean
      belongs_to :account, resource: "Account"
    end
  end
end
