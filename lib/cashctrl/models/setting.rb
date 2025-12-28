# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module Cashctrl
  module Models
    class Setting < Resource
      attribute :fiscal_period_id, type: :integer
      attribute :fiscal_period_name, type: :string, readonly: true
      attribute :default_currency_id, type: :integer
      attribute :default_currency_code, type: :string, readonly: true
      attribute :default_location_id, type: :integer
      attribute :default_location_name, type: :string, readonly: true
      attribute :default_debit_id, type: :integer
      attribute :default_debit_name, type: :string, readonly: true
      attribute :default_credit_id, type: :integer
      attribute :default_credit_name, type: :string, readonly: true
      attribute :default_opening_id, type: :integer
      attribute :default_opening_name, type: :string, readonly: true
      attribute :default_tax_id, type: :integer
      attribute :default_tax_name, type: :string, readonly: true
      attribute :default_order_category_id, type: :integer
      attribute :default_person_category_customer_id, type: :integer
      attribute :default_person_category_vendor_id, type: :integer
      attribute :logo_file_id, type: :integer
      attribute :csv_delimiter, type: :string
      attribute :journal_import_duplicate_check, type: :string
      attribute :journal_import_force_duplicate_detection, type: :boolean
      attribute :tax_accounting_method, type: :string
      attribute :tax_type, type: :string
    end
  end
end
