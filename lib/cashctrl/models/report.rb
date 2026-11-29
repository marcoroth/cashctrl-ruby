# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class Report < Resource
      attribute :name, type: :string
      attribute :type, type: :string
      attribute :data, type: :json
      attribute :columns, type: :json
      attribute :has_children, type: :boolean, readonly: true
    end
  end
end
