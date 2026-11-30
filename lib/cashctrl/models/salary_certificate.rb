# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class SalaryCertificate < Resource
      attribute :person_id, type: :integer
      attribute :person_name, type: :string, readonly: true
      attribute :template_id, type: :integer
      attribute :year, type: :integer
      attribute :values, type: :json
      belongs_to :person, resource: "Person"
    end
  end
end
