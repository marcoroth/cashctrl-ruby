# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class Account < Resource
      attribute :category_id, type: :integer
      attribute :category_display, type: :string, readonly: true
      attribute :account_class, type: :string
      attribute :tax_id, type: :integer
      attribute :tax_name, type: :string, readonly: true
      attribute :currency_id, type: :integer
      attribute :currency_code, type: :string
      attribute :number, type: :string
      attribute :name, type: :string
      attribute :custom, type: :string
      attribute :notes, type: :string
      attribute :attachment_count, type: :integer, readonly: true
      attribute :allocation_count, type: :integer, readonly: true
      attribute :cost_center_ids, type: :string
      attribute :cost_center_numbers, type: :string, readonly: true
      attribute :opening_amount, type: :decimal
      attribute :end_amount, type: :decimal, readonly: true
      attribute :target_min, type: :decimal
      attribute :target_max, type: :decimal
      attribute :target_display, type: :string, readonly: true
      attribute :default_currency_opening_amount, type: :decimal, readonly: true
      attribute :default_currency_end_amount, type: :decimal, readonly: true
      attribute :is_inactive, type: :boolean
      attribute :is_in_salary_type, type: :boolean, readonly: true
      attribute :is_bank_account, type: :boolean, readonly: true
      belongs_to :category, resource: "Account::Category"
      belongs_to :tax, resource: "Tax"
      belongs_to :currency, resource: "Currency"
      nested :attachments, model: "Attachment"
    end
  end
end
