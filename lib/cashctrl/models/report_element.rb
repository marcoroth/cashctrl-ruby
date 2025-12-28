# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module Cashctrl
  module Models
    class ReportElement < Resource
      attribute :collection_id, type: :integer
      attribute :report_id, type: :integer
      attribute :name, type: :string
      attribute :type, type: :string
      attribute :params, type: :json
      attribute :sequence, type: :integer
    end
  end
end
