# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class CostCenter < Resource
      attribute :category_id, type: :integer
      attribute :category_name, type: :string, readonly: true
      attribute :number, type: :string
      attribute :name, type: :string
      attribute :notes, type: :string
      belongs_to :category, resource: "Account::CostCenter::Category"
      nested :attachments, model: "Attachment"
    end
  end
end
