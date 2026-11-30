# frozen_string_literal: true

require_relative "cashctrl/version"
require_relative "cashctrl/configuration"
require_relative "cashctrl/error"
require_relative "cashctrl/errors"
require_relative "cashctrl/client"
require_relative "cashctrl/localized_string"
require_relative "cashctrl/resource"
require_relative "cashctrl/collection"
require_relative "cashctrl/relation"
require_relative "cashctrl/models/loader"

require_relative "cashctrl/resources/base"
require_relative "cashctrl/resources/attachments"
require_relative "cashctrl/resources/import_session"

require_relative "cashctrl/resources/account"
require_relative "cashctrl/resources/account/bank"
require_relative "cashctrl/resources/account/category"
require_relative "cashctrl/resources/account/cost_center"
require_relative "cashctrl/resources/account/cost_center/category"

require_relative "cashctrl/resources/currency"
require_relative "cashctrl/resources/custom_field"
require_relative "cashctrl/resources/custom_field/group"
require_relative "cashctrl/resources/history"
require_relative "cashctrl/resources/location"
require_relative "cashctrl/resources/organization"
require_relative "cashctrl/resources/rounding"
require_relative "cashctrl/resources/sequence_number"
require_relative "cashctrl/resources/setting"
require_relative "cashctrl/resources/tax"
require_relative "cashctrl/resources/text"

require_relative "cashctrl/resources/file"
require_relative "cashctrl/resources/file/category"

require_relative "cashctrl/resources/fiscal_period"
require_relative "cashctrl/resources/fiscal_period/task"

require_relative "cashctrl/resources/inventory/article"
require_relative "cashctrl/resources/inventory/article/category"
require_relative "cashctrl/resources/inventory/article/import"
require_relative "cashctrl/resources/inventory/asset"
require_relative "cashctrl/resources/inventory/asset/category"
require_relative "cashctrl/resources/inventory/unit"

require_relative "cashctrl/resources/journal"
require_relative "cashctrl/resources/journal/import"
require_relative "cashctrl/resources/journal/import/entry"

require_relative "cashctrl/resources/order"
require_relative "cashctrl/resources/order/book_entry"
require_relative "cashctrl/resources/order/category"
require_relative "cashctrl/resources/order/document"
require_relative "cashctrl/resources/order/layout"
require_relative "cashctrl/resources/order/payment"

require_relative "cashctrl/resources/person"
require_relative "cashctrl/resources/person/category"
require_relative "cashctrl/resources/person/import"
require_relative "cashctrl/resources/person/title"

require_relative "cashctrl/resources/report"
require_relative "cashctrl/resources/report/collection"
require_relative "cashctrl/resources/report/element"

require_relative "cashctrl/resources/salary/book_entry"
require_relative "cashctrl/resources/salary/category"
require_relative "cashctrl/resources/salary/certificate"
require_relative "cashctrl/resources/salary/certificate/document"
require_relative "cashctrl/resources/salary/certificate/template"
require_relative "cashctrl/resources/salary/document"
require_relative "cashctrl/resources/salary/field"
require_relative "cashctrl/resources/salary/insurance/type"
require_relative "cashctrl/resources/salary/layout"
require_relative "cashctrl/resources/salary/payment"
require_relative "cashctrl/resources/salary/setting"
require_relative "cashctrl/resources/salary/statement"
require_relative "cashctrl/resources/salary/status"
require_relative "cashctrl/resources/salary/sum"
require_relative "cashctrl/resources/salary/template"
require_relative "cashctrl/resources/salary/type"

module CashCtrl
  singleton_class.attr_writer :configuration

  def self.configuration
    @configuration ||= Configuration.new
  end

  def self.configure
    yield(configuration) if block_given?
    configuration
  end

  def self.client
    @client ||= Client.new(
      org: configuration.org,
      api_key: configuration.api_key,
      language: configuration.language
    )
  end

  def self.reset!
    @client = nil
    @configuration = nil
  end

  Account = Resources::Account
  Currency = Resources::Currency
  CustomField = Resources::CustomField
  File = Resources::File
  FiscalPeriod = Resources::FiscalPeriod
  History = Resources::History
  Inventory = Resources::Inventory
  Journal = Resources::Journal
  Location = Resources::Location
  Order = Resources::Order
  Organization = Resources::Organization
  Person = Resources::Person
  Report = Resources::Report
  Rounding = Resources::Rounding
  Salary = Resources::Salary
  SequenceNumber = Resources::SequenceNumber
  Setting = Resources::Setting
  Tax = Resources::Tax
  Text = Resources::Text
end
