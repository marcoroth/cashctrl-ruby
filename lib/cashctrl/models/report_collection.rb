# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class ReportCollection < Resource
      attribute :name, type: :string
      attribute :fiscal_period_id, type: :integer
      attribute :elements, type: :json
    end
  end
end
