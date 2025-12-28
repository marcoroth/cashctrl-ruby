# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module Cashctrl
  module Models
    class SalaryStatement < Resource
      attribute :person_id, type: :integer
      attribute :person_name, type: :string, readonly: true
      attribute :period_start, type: :date
      attribute :period_end, type: :date
      attribute :status, type: :string
      attribute :total_gross, type: :decimal, readonly: true
      attribute :total_net, type: :decimal, readonly: true
    end
  end
end
