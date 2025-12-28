# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module Cashctrl
  module Models
    class FiscalPeriod < Resource
      attribute :name, type: :string
      attribute :start, type: :date
      attribute :end, type: :date
      attribute :is_current, type: :boolean, readonly: true
      attribute :is_closed, type: :boolean, readonly: true
      attribute :is_custom, type: :boolean
    end
  end
end
