# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module Cashctrl
  module Models
    class CertificateDocument < Resource
      attribute :certificate_id, type: :integer
      attribute :layout_id, type: :integer
      attribute :name, type: :string
      attribute :file_id, type: :integer, readonly: true
    end
  end
end
