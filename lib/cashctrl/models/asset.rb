# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class Asset < Resource
      attribute :category_id, type: :integer
      attribute :category_name, type: :string, readonly: true
      attribute :nr, type: :string
      attribute :name, type: :string
      attribute :date_acquired, type: :date
      attribute :value_acquisition, type: :decimal
      attribute :value_current, type: :decimal, readonly: true
      attribute :value_depreciation, type: :decimal, readonly: true
      attribute :value_salvage, type: :decimal
      attribute :depreciation_type, type: :string
      attribute :depreciation_rate, type: :decimal
      attribute :useful_life, type: :integer
      attribute :account_asset_id, type: :integer
      attribute :account_asset_name, type: :string, readonly: true
      attribute :account_depreciation_id, type: :integer
      attribute :account_depreciation_name, type: :string, readonly: true
      attribute :account_expense_id, type: :integer
      attribute :account_expense_name, type: :string, readonly: true
      attribute :custom, type: :string
      attribute :notes, type: :string
      attribute :attachment_count, type: :integer, readonly: true
      attribute :is_inactive, type: :boolean
      belongs_to :category, resource: "Inventory::Asset::Category"
      belongs_to :account_asset, resource: "Account"
      belongs_to :account_depreciation, resource: "Account"
      belongs_to :account_expense, resource: "Account"
      nested :attachments, model: "Attachment"
    end
  end
end
