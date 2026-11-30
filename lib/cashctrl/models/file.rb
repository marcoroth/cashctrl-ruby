# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class File < Resource
      attribute :category_id, type: :integer
      attribute :category_name, type: :string, readonly: true
      attribute :name, type: :string
      attribute :mime_type, type: :string
      attribute :size, type: :integer, readonly: true
      attribute :width, type: :integer, readonly: true
      attribute :height, type: :integer, readonly: true
      attribute :notes, type: :string
      attribute :is_archived, type: :boolean, readonly: true
      belongs_to :category, resource: "File::Category"
    end
  end
end
