# frozen_string_literal: true

# This file is auto-generated from schema.yml. Do not edit manually.

module CashCtrl
  module Models
    class Person < Resource
      attribute :category_id, type: :integer
      attribute :category_name, type: :string, readonly: true
      attribute :category_display, type: :string, readonly: true
      attribute :thumbnail_file_id, type: :integer
      attribute :certificate_template_id, type: :integer
      attribute :certificate_values, type: :string
      attribute :title, type: :string, readonly: true
      attribute :title_id, type: :integer
      attribute :title_sentence, type: :string, readonly: true
      attribute :gender, type: :string
      attribute :gender_name, type: :string, readonly: true
      attribute :nr, type: :string
      attribute :name, type: :string, readonly: true
      attribute :first_name, type: :string
      attribute :last_name, type: :string
      attribute :company, type: :string
      attribute :position, type: :string
      attribute :industry, type: :string
      attribute :department, type: :string
      attribute :language, type: :string
      attribute :language_name, type: :string, readonly: true
      attribute :iban, type: :string
      attribute :bic, type: :string
      attribute :vat_uid, type: :string
      attribute :date_birth, type: :date
      attribute :discount_percentage, type: :decimal
      attribute :discount_inherited, type: :decimal, readonly: true
      attribute :discount_effective, type: :decimal, readonly: true
      attribute :notes, type: :string
      attribute :email_work, type: :string
      attribute :email_private, type: :string
      attribute :phone_work, type: :string
      attribute :phone_private, type: :string
      attribute :mobile_work, type: :string
      attribute :mobile_private, type: :string
      attribute :url, type: :string
      attribute :address, type: :string
      attribute :zip, type: :string
      attribute :city, type: :string
      attribute :canton, type: :string
      attribute :country, type: :string
      attribute :country_name, type: :string, readonly: true
      attribute :superior_id, type: :integer
      attribute :superior_name, type: :string, readonly: true
      attribute :color, type: :string
      attribute :alt_name, type: :string
      attribute :user_id, type: :integer
      attribute :location_id, type: :integer
      attribute :location_name, type: :string, readonly: true
      attribute :ssn, type: :string
      attribute :insurance_nr, type: :string
      attribute :insurance_member_nr, type: :string
      attribute :custom, type: :string
      attribute :attachment_count, type: :integer, readonly: true
      attribute :children_count, type: :integer, readonly: true
      attribute :is_customer, type: :boolean
      attribute :is_vendor, type: :boolean
      attribute :is_employee, type: :boolean
      attribute :is_insurance, type: :boolean
      attribute :is_family, type: :boolean
      attribute :is_auto_fill_responsible_person, type: :boolean
      attribute :is_inactive, type: :boolean
      belongs_to :category, resource: "Person::Category"
      belongs_to :superior, resource: "Person"
      belongs_to :location, resource: "Location"
      has_many :orders, resource: "Order", foreign_key: :associate_id
      has_many :journals, resource: "Journal", foreign_key: :associate_id
      nested :attachments, model: "Attachment"
    end
  end
end
