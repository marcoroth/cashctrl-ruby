# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class SalaryType < Resource
      attribute :name, type: :string
      attribute :description, type: :string
      attribute :account_id, type: :integer
      attribute :account_name, type: :string, readonly: true
    end
  end
end
