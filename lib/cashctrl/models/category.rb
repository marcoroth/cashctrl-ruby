# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module Cashctrl
  module Models
    class Category < Resource
      attribute :parent_id, type: :integer
      attribute :name, type: :string
      attribute :sequence, type: :integer
    end
  end
end
