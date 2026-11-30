# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class Order < Resource
      attribute :category_id, type: :integer
      attribute :category_name, type: :string, readonly: true
      attribute :category_display, type: :string, readonly: true
      attribute :associate_id, type: :integer
      attribute :associate_name, type: :string, readonly: true
      attribute :responsible_person_id, type: :integer
      attribute :responsible_person_name, type: :string, readonly: true
      attribute :type, type: :string
      attribute :nr, type: :string
      attribute :status, type: :string
      attribute :status_name, type: :string, readonly: true
      attribute :date, type: :date
      attribute :due_date, type: :date
      attribute :currency_id, type: :integer
      attribute :currency_code, type: :string, readonly: true
      attribute :currency_rate, type: :decimal
      attribute :discount_percentage, type: :decimal
      attribute :rounding_id, type: :integer
      attribute :description, type: :string
      attribute :header, type: :string
      attribute :footer, type: :string
      attribute :items, type: :json
      attribute :custom, type: :string
      attribute :notes, type: :string
      attribute :total, type: :decimal, readonly: true
      attribute :total_default_currency, type: :decimal, readonly: true
      attribute :attachment_count, type: :integer, readonly: true
      attribute :recurrence, type: :string
      attribute :start_date, type: :date
      attribute :end_date, type: :date
      attribute :days_before, type: :integer
      attribute :notify_type, type: :string
      attribute :notify_person_id, type: :integer
      attribute :notify_user_id, type: :integer
      attribute :notify_email, type: :string
      attribute :is_recurring, type: :boolean, readonly: true
      belongs_to :category, resource: "Order::Category"
      belongs_to :associate, resource: "Person"
      belongs_to :responsible_person, resource: "Person"
      belongs_to :currency, resource: "Currency"
      belongs_to :rounding, resource: "Rounding"
      nested :items, model: "OrderItem"
      nested :attachments, model: "Attachment"
    end
  end
end
