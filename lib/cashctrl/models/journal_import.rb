# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class JournalImport < Resource
      attribute :account_id, type: :integer
      attribute :account_name, type: :string, readonly: true
      attribute :name, type: :string
      attribute :date_start, type: :date
      attribute :date_end, type: :date
      attribute :total_entries, type: :integer, readonly: true
      attribute :mapped_entries, type: :integer, readonly: true
      attribute :booked_entries, type: :integer, readonly: true
    end
  end
end
