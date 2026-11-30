# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class SalaryStatement < Resource
      attribute :person_id, type: :integer
      attribute :person_name, type: :string, readonly: true
      attribute :period_start, type: :date
      attribute :period_end, type: :date
      attribute :status, type: :string
      attribute :total_gross, type: :decimal, readonly: true
      attribute :total_net, type: :decimal, readonly: true
      belongs_to :person, resource: "Person"
      nested :attachments, model: "Attachment"
    end
  end
end
