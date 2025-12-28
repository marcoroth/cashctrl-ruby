# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module Cashctrl
  module Models
    class SalaryBookEntry < Resource
      attribute :salary_id, type: :integer
      attribute :statement_id, type: :integer
      attribute :account_id, type: :integer
      attribute :account_name, type: :string, readonly: true
      attribute :description, type: :string
      attribute :amount, type: :decimal
    end
  end
end
