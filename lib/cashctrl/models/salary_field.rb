# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class SalaryField < Resource
      attribute :type_id, type: :integer
      attribute :name, type: :string
      attribute :description, type: :string
      attribute :calc_formula, type: :string
      attribute :sequence, type: :integer
      attribute :is_visible, type: :boolean
    end
  end
end
