# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class Location < Resource
      attribute :name, type: :string
      attribute :address, type: :string
      attribute :zip, type: :string
      attribute :city, type: :string
      attribute :country, type: :string
      attribute :country_name, type: :string, readonly: true
      attribute :logo_file_id, type: :integer
      attribute :bic, type: :string
      attribute :iban, type: :string
      attribute :qr_iban, type: :string
      attribute :vat_uid, type: :string
      attribute :is_default, type: :boolean
    end
  end
end
