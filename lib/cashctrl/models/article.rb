# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class Article < Resource
      attribute :category_id, type: :integer
      attribute :category_name, type: :string, readonly: true
      attribute :nr, type: :string
      attribute :name, type: :string
      attribute :description, type: :string
      attribute :unit_id, type: :integer
      attribute :unit_name, type: :string, readonly: true
      attribute :unit_price, type: :decimal
      attribute :sales_account_id, type: :integer
      attribute :sales_account_name, type: :string, readonly: true
      attribute :purchase_account_id, type: :integer
      attribute :purchase_account_name, type: :string, readonly: true
      attribute :sales_tax_id, type: :integer
      attribute :sales_tax_name, type: :string, readonly: true
      attribute :purchase_tax_id, type: :integer
      attribute :purchase_tax_name, type: :string, readonly: true
      attribute :currency_id, type: :integer
      attribute :currency_code, type: :string, readonly: true
      attribute :last_purchase_price, type: :decimal, readonly: true
      attribute :last_sales_price, type: :decimal, readonly: true
      attribute :bin_location, type: :string
      attribute :stock, type: :decimal
      attribute :min_stock, type: :decimal
      attribute :custom, type: :string
      attribute :notes, type: :string
      attribute :attachment_count, type: :integer, readonly: true
      attribute :is_stock_article, type: :boolean
      attribute :is_purchase_price_gross, type: :boolean
      attribute :is_sales_price_gross, type: :boolean
      attribute :is_inactive, type: :boolean
      belongs_to :category, resource: "Inventory::Article::Category"
      belongs_to :unit, resource: "Inventory::Unit"
      belongs_to :sales_account, resource: "Account"
      belongs_to :purchase_account, resource: "Account"
      belongs_to :sales_tax, resource: "Tax"
      belongs_to :purchase_tax, resource: "Tax"
      belongs_to :currency, resource: "Currency"
      nested :attachments, model: "Attachment"
    end
  end
end
