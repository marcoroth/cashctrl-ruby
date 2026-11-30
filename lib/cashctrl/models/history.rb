# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class History < Resource
      attribute :type, type: :string
      attribute :action, type: :string
      attribute :entity_id, type: :integer
      attribute :entity_name, type: :string
      attribute :user_id, type: :integer
      attribute :user_name, type: :string
      attribute :date, type: :datetime
      attribute :description, type: :string
      attribute :changes, type: :json
    end
  end
end
