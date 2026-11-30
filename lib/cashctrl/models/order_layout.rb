# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class OrderLayout < Resource
      attribute :type, type: :string
      attribute :name, type: :string
      attribute :page_size, type: :string
      attribute :margin_top, type: :decimal
      attribute :margin_bottom, type: :decimal
      attribute :margin_left, type: :decimal
      attribute :margin_right, type: :decimal
      attribute :is_default, type: :boolean
    end
  end
end
