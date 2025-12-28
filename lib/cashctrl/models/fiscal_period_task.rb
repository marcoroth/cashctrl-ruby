# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module Cashctrl
  module Models
    class FiscalPeriodTask < Resource
      attribute :fiscal_period_id, type: :integer
      attribute :name, type: :string
      attribute :description, type: :string
      attribute :is_done, type: :boolean
    end
  end
end
