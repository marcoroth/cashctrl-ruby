# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module Cashctrl
  module Models
    class CustomField < Resource
      attribute :type, type: :string
      attribute :group_id, type: :integer
      attribute :group_name, type: :string, readonly: true
      attribute :name, type: :string
      attribute :description, type: :string
      attribute :data_type, type: :string
      attribute :values, type: :string
      attribute :is_multi, type: :boolean
    end
  end
end
