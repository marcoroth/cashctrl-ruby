# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class Attachment < Resource
      attribute :file_id, type: :integer
      attribute :name, type: :string
      attribute :mime_type, type: :string
      belongs_to :file, resource: "File"
    end
  end
end
