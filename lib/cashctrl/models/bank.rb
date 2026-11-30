# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class Bank < Resource
      attribute :account_id, type: :integer
      attribute :account_name, type: :string, readonly: true
      attribute :name, type: :string
      attribute :iban, type: :string
      attribute :bic, type: :string
      attribute :qr_iban, type: :string
      belongs_to :account, resource: "Account"
      nested :attachments, model: "Attachment"
    end
  end
end
