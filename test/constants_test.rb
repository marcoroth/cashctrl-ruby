# frozen_string_literal: true

require "test_helper"

class ConstantsTest < Minitest::Spec
  it "exposes every resource below a top-level constant" do
    assert_equal CashCtrl::Resources::File, CashCtrl::File
    assert_equal CashCtrl::Resources::File::Category, CashCtrl::File::Category
    assert_equal CashCtrl::Resources::History, CashCtrl::History
    assert_equal CashCtrl::Resources::Inventory::Article, CashCtrl::Inventory::Article
    assert_equal CashCtrl::Resources::Inventory::Asset::Category, CashCtrl::Inventory::Asset::Category
    assert_equal CashCtrl::Resources::Salary::Statement, CashCtrl::Salary::Statement
    assert_equal CashCtrl::Resources::Salary::Insurance::Type, CashCtrl::Salary::Insurance::Type
    assert_equal CashCtrl::Resources::Account::CostCenter::Category, CashCtrl::Account::CostCenter::Category
    assert_equal CashCtrl::Resources::Journal::Import::Entry, CashCtrl::Journal::Import::Entry
  end

  it "keeps Ruby's File reachable" do
    assert_equal "a/b", ::File.join("a", "b")
    refute_equal ::File, CashCtrl::File
  end

  it "has a client accessor for every resource class" do
    resources = ObjectSpace.each_object(Class).select { |klass| klass < CashCtrl::Resources::Base && klass.api_path }
    accessors = CashCtrl::Client::RESOURCES.values.map { |name| CashCtrl::Resources.const_get(name) }

    assert_empty resources - accessors
  end
end
