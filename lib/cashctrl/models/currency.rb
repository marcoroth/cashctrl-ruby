# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class Currency < Resource
      attribute :code, type: :string
      attribute :description, type: :string
      attribute :rate, type: :decimal
      attribute :value, type: :string, readonly: true
      attribute :index, type: :string, readonly: true
      attribute :text, type: :string, readonly: true
      attribute :is_default, type: :boolean
      attribute :is_auto, type: :boolean
    end
  end
end
