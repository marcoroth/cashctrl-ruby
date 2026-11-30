# CashCtrl Ruby

A Ruby gem to interact with the [CashCtrl](https://cashctrl.com) Swiss accounting software API.

## Installation

Add this line to your application's Gemfile:

```ruby
gem "cashctrl"
```

And then execute:

```bash
bundle install
```

Or install it yourself as:

```bash
gem install cashctrl
```

## Configuration

### Global Configuration

```ruby
CashCtrl.configure do |config|
  config.org = "your-organization"
  config.api_key = ENV["CASHCTRL_API_KEY"]
  config.language = "en"
end
```

- `org` - Your CashCtrl subdomain
- `api_key` - Your API key
- `language` - Optional: `en`, `de`, `fr`, `it` (default: `en`)

### Per-Client Configuration

For multi-tenant applications or testing:

```ruby
client = CashCtrl::Client.new(
  org: "other-organization",
  api_key: "different-api-key",
  language: "de"
)
```

## Usage

### Two API Styles

The gem supports two usage patterns:

#### 1. Class Methods (uses global configuration)

**List all accounts:**

```ruby
CashCtrl::Account.list
```

**Find a specific account:**

```ruby
CashCtrl::Account.find(1)
```

**Create an account:**

```ruby
account = CashCtrl::Account.create(number: "1000", name: "Cash", category_id: 1)
account.persisted? # => true
account.id
```

`create` returns the new record, read back from CashCtrl. If CashCtrl rejects it, you get the unsaved record with `errors` filled. `create!` raises `CashCtrl::ValidationError` instead. Resources that have no `read` endpoint return the API response.

**Update an account:**

```ruby
CashCtrl::Account.update(1, name: "Updated Name")
```

`update` reads the record first and sends your changes merged over its current values, so fields you leave out keep their value. It returns the reloaded record, or the record with `errors` if CashCtrl rejected it. `update!` raises `CashCtrl::ValidationError` instead. To send exactly the fields you pass and nothing else, use `replace`:

```ruby
CashCtrl::Account.replace(1, number: "1000", name: "Cash", category_id: 1)
```

**Delete accounts:**

```ruby
CashCtrl::Account.delete(1, 2, 3)   # one delete.json request
CashCtrl::Account.delete([1, 2, 3])
CashCtrl::Account.destroy(1, 2)     # loads and destroys each record
CashCtrl::Account.where(category_id: 9).delete_all
CashCtrl::Account.where(category_id: 9).destroy_all
```

`delete` and `delete_all` send the ids in a single request and return the API response. `destroy` and `destroy_all` return the destroyed records, with `errors` filled for any that CashCtrl refused to delete.

Attributes and filters can be passed in snake_case. They are converted to CashCtrl's camelCase names before the request is sent, and camelCase keys are passed through unchanged. Keys inside nested arrays and hashes (like order `items`) are sent as given.

#### 2. Client Instance (custom configuration)

```ruby
client = CashCtrl::Client.new(org: "myorg", api_key: "key")

client.accounts.list
client.accounts.find(1)
client.accounts.create(number: "1000", name: "Cash", category_id: 1)
client.people.list
client.orders.list
client.salary_statements.list
```

Every resource has an accessor named after its constant: `CashCtrl::Account::CostCenter` is `client.account_cost_centers`, `CashCtrl::Inventory::Article` is `client.inventory_articles`, `CashCtrl::Person` is `client.people`. The full list is in `CashCtrl::Client::RESOURCES`.

#### Querying

`all`, `where`, `order`, `limit` and `offset` return a lazy, chainable `CashCtrl::Relation`. Nothing is requested until you enumerate it, and `all` fetches every page.

```ruby
CashCtrl::Journal.all
CashCtrl::Journal.where(fiscal_period_id: 3).order(date_added: :desc).limit(20)
CashCtrl::Person.where(last_name: "Lovelace").where(category_id: 3).order(:first_name)
CashCtrl::Person.offset(100).limit(50).to_a
```

`where` sends list parameters like `query`, `category_id`, `fiscal_period_id`, `only_active` and `columns` (and `type` for orders and order categories) as they are. Every other condition becomes an equality filter in CashCtrl's filter JSON. Pass `filter:` with a hash for more equality filters or with an array of raw CashCtrl filters:

```ruby
CashCtrl::Person.where(filter: [{ comparison: "like", field: "firstName", value: "Ad" }])
```

**Finding records:**

```ruby
CashCtrl::Account.find(1)          # raises CashCtrl::NotFoundError when missing
CashCtrl::Account.find(1, 2, 3)    # => [account, account, account]
CashCtrl::Person.find_by(last_name: "Lovelace")
CashCtrl::Person.find_by!(last_name: "Lovelace")
```

**Calculations and batches:**

```ruby
CashCtrl::Account.first
CashCtrl::Account.first(5)
CashCtrl::Account.last
CashCtrl::Journal.where(fiscal_period_id: 3).count # uses the total from list.json
CashCtrl::Person.exists?(last_name: "Lovelace")
CashCtrl::Account.pluck(:number, :name)

CashCtrl::Journal.find_each(batch_size: 200) { |entry| puts entry.title }
CashCtrl::Journal.in_batches(of: 200) { |entries| puts entries.size }
```

The same methods work on client accessors: `client.accounts.where(category_id: 1).first`.

`list` still sends a single `list.json` request and returns a `CashCtrl::Collection` with `total`, `summary` and `properties`.

### Core Resources

#### Accounts

**List accounts:**

```ruby
CashCtrl::Account.list
```

**Find account by number:**

```ruby
CashCtrl::Account.find_by_number("1000")
```

**Get account balance:**

```ruby
CashCtrl::Account.balance(id: 1, date: "2024-12-31")
```

**Account categories:**

```ruby
CashCtrl::Account::Category.list
CashCtrl::Account::Category.tree
CashCtrl::Account::Category.tree(4) # the tree below category 4
```

`tree` returns a collection of typed records. Each node has `children`, which are typed records as well:

```ruby
CashCtrl::Account::Category.tree.each do |category|
  puts category.name
  category.children.each { |child| puts "  #{child.name}" }
end
```

**Bank accounts:**

```ruby
CashCtrl::Account::Bank.list
CashCtrl::Account::Bank.create(name: "Main Bank", account_id: 1)
```

**Cost centers:**

```ruby
CashCtrl::Account::CostCenter.list
CashCtrl::Account::CostCenter.balance(id: 1)
```

#### Persons (Contacts)

```ruby
CashCtrl::Person.list
CashCtrl::Person.find(1)
CashCtrl::Person.create(first_name: "John", last_name: "Doe", is_customer: true)
CashCtrl::Person.categorize(ids: [1, 2], target: 5)
```

**Person categories:**

```ruby
CashCtrl::Person::Category.list
CashCtrl::Person::Category.tree
```

**Import people from a vCard, Excel or CSV file:**

```ruby
file_id = CashCtrl::File.upload("contacts.vcf")
import_id = CashCtrl::Person::Import.create(file_id: file_id)["insertId"]
CashCtrl::Person::Import.preview(id: import_id)
CashCtrl::Person::Import.execute(id: import_id)
```

Excel and CSV imports need a column mapping first (`mapping(id:, mapping: [{ from: "Name", to: "name" }])`, field names from `mapping_combo`). Articles work the same way through `CashCtrl::Inventory::Article::Import`.

**Titles (Mr., Mrs., etc.):**

```ruby
CashCtrl::Person::Title.list
```

#### Orders (Invoices, Quotes, etc.)

```ruby
CashCtrl::Order.list
CashCtrl::Order.find(1)
CashCtrl::Order.create(
  associate_id: 1,
  category_id: 1,
  items: [{ accountId: 100, name: "Service", unitPrice: 100 }]
)
CashCtrl::Order.update_status(ids: [1, 2], status_id: 16)
CashCtrl::Order.continue(ids: [1], category_id: 4, date: "2028-01-01")
CashCtrl::Order.dossier(id: 1)
CashCtrl::Order.dossier_add(group_id: 7, ids: [10, 20])
CashCtrl::Order.update_attachments(id: 1, file_ids: [5, 6])
```

**Order documents (PDF generation):**

```ruby
CashCtrl::Order::Document.find(1)
CashCtrl::Order::Document.read_pdf(ids: [1, 2])
CashCtrl::Order::Document.read_zip(ids: [1, 2])
CashCtrl::Order::Document.mail(
  order_ids: [1],
  mail_from: "billing@example.com",
  mail_to: "client@example.com",
  mail_subject: "Your invoice",
  mail_text: "Please find your invoice attached."
)
```

**Order payment files (pain.001):**

```ruby
CashCtrl::Order::Payment.download(order_ids: [1, 2], date: "2028-01-31")
```

**Order categories:**

```ruby
CashCtrl::Order::Category.list
```

#### Journal Entries

```ruby
CashCtrl::Journal.list
CashCtrl::Journal.find(1)
```

**Create with account IDs:**

```ruby
CashCtrl::Journal.create(
  debit_id: 1,
  credit_id: 2,
  amount: 100.00,
  date_added: "2024-01-15",
  title: "Payment received"
)
```

**Create with account numbers:**

```ruby
CashCtrl::Journal.create(
  debit: "1000",
  credit: "2000",
  amount: 100.00,
  date_added: "2024-01-15",
  title: "Payment received"
)
```

**Create with Account objects:**

```ruby
cash_account = CashCtrl::Account.find_by_number("1000")
bank_account = CashCtrl::Account.find_by_number("1020")

CashCtrl::Journal.create(
  debit: cash_account,
  credit: bank_account,
  amount: 500.00,
  date_added: "2024-01-15",
  title: "Cash deposit"
)
```

#### Currencies

```ruby
CashCtrl::Currency.list
CashCtrl::Currency.find(1)
CashCtrl::Currency.exchange_rate(from: "CHF", to: "EUR", date: "2024-01-15")
```

#### Tax Rates

```ruby
CashCtrl::Tax.list
CashCtrl::Tax.find(1)
CashCtrl::Tax.create(name: "VAT 8.1%", percentage: 8.1)
```

#### Fiscal Periods

```ruby
CashCtrl::FiscalPeriod.list
CashCtrl::FiscalPeriod.current
CashCtrl::FiscalPeriod.result(id: 1)
CashCtrl::FiscalPeriod.switch(id: 2)
CashCtrl::FiscalPeriod.complete(id: 1)
CashCtrl::FiscalPeriod.book_depreciations(id: 1, depreciation: [40, 41])
CashCtrl::FiscalPeriod.book_exchangediff(id: 1, exchange_diff: [{ accountId: 12, currencyRate: 0.95 }])
CashCtrl::FiscalPeriod.complete_months(id: 1, months: ["2028-01", "2028-02"])
```

**Get journals for the current fiscal period**

```ruby
period = CashCtrl::FiscalPeriod.current
journals = CashCtrl::Journal.where(fiscal_period_id: period.id)
```

#### Reports

```ruby
CashCtrl::Report.tree
```

**Report collections:**

```ruby
CashCtrl::Report::Collection.find(1)
CashCtrl::Report::Collection.meta(id: 1, fiscal_period: 25)
CashCtrl::Report::Collection.download_pdf(id: 1, start_date: "2028-01-01", end_date: "2028-06-30")
CashCtrl::Report::Collection.download_annual_report(fiscal_period_id: 25)
```

**Report elements:**

```ruby
CashCtrl::Report::Element.find(1)
CashCtrl::Report::Element.data(id: 1, fiscal_period: 25)
CashCtrl::Report::Element.download_xlsx(id: 1)
CashCtrl::Report::Element.download_xml(id: 1)
```

The report methods take `start_date`, `end_date`, `fiscal_period`, `language` and `sort`.

#### Inventory

**Articles:**

```ruby
CashCtrl::Inventory::Article.list
CashCtrl::Inventory::Article.create(name: "Product", sales_price: 50.00)
```

**Fixed assets:**

```ruby
CashCtrl::Inventory::Asset.list
```

**Units:**

```ruby
CashCtrl::Inventory::Unit.list
```

#### Salary

```ruby
CashCtrl::Salary::Statement.calculate(person_id: 5, template_id: 2, date: "2028-01-31")
CashCtrl::Salary::Statement.update_status(ids: [1, 2], status_id: 3)
CashCtrl::Salary::Document.read_pdf(ids: [1, 2])
CashCtrl::Salary::Document.mail(
  statement_ids: [1, 2],
  mail_from: "hr@example.com",
  mail_subject: "Your payslip",
  mail_text: "Please find your payslip attached."
)
CashCtrl::Salary::Certificate::Document.read_pdf(ids: [7])
CashCtrl::Salary::Payment.download(statement_ids: [1, 2], date: "2028-01-25")
```

#### Organization

```ruby
logo = CashCtrl::Organization.logo # PNG, GIF or JPEG bytes
```

#### Files

```ruby
client.files.list
client.files.get(id: 1)

file_id = client.files.upload("receipts/2026-11-invoice.pdf")
file_id = client.files.upload(io, name: "receipt.jpg", category_id: 3)

client.journals.update_attachments(id: 123, file_ids: [file_id])
```

`upload` runs CashCtrl's three upload steps (prepare, PUT to the write URL, persist) and returns the new file ID. `update_attachments` replaces all attachments of the entry. Use `add_attachments` to keep the existing ones:

```ruby
CashCtrl::Journal.add_attachments(id: 123, file_ids: [file_id])
CashCtrl::Journal.attach(123, "receipts/2026-11-invoice.pdf")
```

### Typed Models & Collections

API responses are automatically converted to typed Ruby objects.

**List returns a Collection:**

```ruby
accounts = CashCtrl::Account.list
accounts.class
accounts.total
accounts.each { |a| puts a.name }
```

**Individual records are typed models:**

```ruby
account = accounts.first
account.class
account.id
account.name
account.number
```

**Read also returns typed models:**

```ruby
account = CashCtrl::Account.find(1)
account.class
```

#### Type Coercion

Fields are automatically converted to appropriate Ruby types.

**DateTime fields:**

```ruby
account = CashCtrl::Account.find(1)
account.created
account.last_updated
```

**BigDecimal for monetary values:**

```ruby
account.opening_amount
account.end_amount
```

**Booleans:**

```ruby
account.is_inactive
```

**Date fields:**

```ruby
person = CashCtrl::Person.find(1)
person.date_birth
```

#### Accessing Raw API Response

The original record data is always available, and records returned from `create`, `update` and `save` also keep the raw API response:

```ruby
account = CashCtrl::Account.find(1)
account.raw_data # => { "id" => 1, "number" => "1000", ... }

account = CashCtrl::Account.create(number: "1000", name: "Cash", category_id: 1)
account.response # => { "success" => true, "insertId" => 1, "message" => "..." }
```

### Working with Records

Records know the resource and client that loaded them, so they can save, update, destroy and reload themselves.

**Build and save a new record:**

```ruby
person = CashCtrl::Person.new(first_name: "Ada", last_name: "Lovelace")
person.new_record? # => true
person.save        # => true
person.id
person.persisted?  # => true
```

**Change a loaded record:**

```ruby
person = CashCtrl::Person.find(1)
person.first_name = "Grace"
person.save

person.update(last_name: "Hopper")
person.reload
person.destroy
person.destroyed? # => true
```

`client.people.build(first_name: "Ada")` builds a record bound to a specific client.

**Attributes and dirty tracking:**

```ruby
person.assign_attributes(first_name: "Grace", notes: "Admiral")
person.attributes          # => { "id" => 1, "first_name" => "Grace", ... }
person.changed?            # => true
person.changed             # => ["first_name", "notes"]
person.changes             # => { "first_name" => ["Ada", "Grace"], "notes" => [nil, "Admiral"] }
person.first_name_changed? # => true
person.first_name_was      # => "Ada"
person.save
person.saved_changes
```

**Validation errors:**

`save` and `update` return `false` when CashCtrl rejects the record and fill `errors` from CashCtrl's error list. `save!` and `update!` raise `CashCtrl::ValidationError` instead.

```ruby
person = CashCtrl::Person.new
person.save                     # => false
person.errors[:first_name]      # => ["This field cannot be empty."]
person.errors.full_messages     # => ["First name This field cannot be empty."]

begin
  person.save!
rescue CashCtrl::ValidationError => e
  e.record
  e.errors
end
```

**Attachments:**

Records of resources with attachments (accounts, banks, cost centers, articles, assets, journal entries, orders, people and salary statements) can attach files. Paths and IO objects are uploaded first; file IDs and `CashCtrl::Models::File` records are attached as they are. Existing attachments are kept.

```ruby
journal = CashCtrl::Journal.find(123)
journal.attach("receipts/2026-11-invoice.pdf", 42)
```

### Associations

Foreign keys have readers that load the associated record on first access, from the same client, and keep it until the key changes or the record is reloaded. An empty or missing key returns `nil`.

```ruby
journal = CashCtrl::Journal.find(9)
journal.debit            # => #<CashCtrl::Models::Account number: "6500", ...>
journal.credit
journal.associate        # => the person, or nil
journal.currency
journal.tax

order = CashCtrl::Order.find(3)
order.associate
order.category           # bound to CashCtrl::Order::Category

person = CashCtrl::Person.find(7)
person.category          # bound to CashCtrl::Person::Category
person.superior
```

Categories are bound to the category resource of their record, so `person.category.children` and `person.category.save` use the person categories.

**Assigning records:**

```ruby
journal.debit = CashCtrl::Account.find_by_number("6500") # sets debit_id
journal.save

CashCtrl::Order.create(associate: ada, category: invoices, date: "2028-01-15", items: [...])
CashCtrl::Order.where(associate: ada)
```

**Nested records:**

Journal and order items and attachments are typed records with their own associations:

```ruby
journal.items.each do |item|
  puts "#{item.account.number} #{item.debit} #{item.credit} #{item.description}"
end

order.items.first.unit_price
order.items.first.account
order.items.first.unit

journal.attachments.first.name
journal.attachments.first.file # => the CashCtrl::Models::File
```

**Has many:**

```ruby
person.orders                    # => CashCtrl::Order.where(associate_id: person.id)
person.orders.where(category: invoices).count
person.journals.where(fiscal_period_id: 25)
```

**Avoiding a request per record:**

`includes` loads the associations of every record in the relation up front. Accounts, taxes, currencies, units and categories come from a single list request; other records are loaded once per distinct id.

```ruby
CashCtrl::Journal.where(fiscal_period_id: 25).includes(:debit, :credit).each do |journal|
  puts "#{journal.debit.number} -> #{journal.credit.number} #{journal.amount}"
end

CashCtrl::Order.includes(:associate, :category).limit(20)
```

Updating a record resends its items as CashCtrl returned them. To replace them, assign new items as hashes or `CashCtrl::Models::JournalItem` / `CashCtrl::Models::OrderItem` records.

### Localized Strings (i18n)

CashCtrl returns multi-language strings in XML format. These are automatically parsed into `LocalizedString` objects.

**Localized fields return LocalizedString objects:**

```ruby
account = CashCtrl::Account.find(1)
account.category_display.class
```

**Access specific languages:**

```ruby
account.category_display.de
account.category_display.en
account.category_display.fr
account.category_display.it
```

**`to_s` returns the value for the current locale:**

```ruby
account.category_display.to_s
```

**Get all translations as a hash:**

```ruby
account.category_display.to_h
```

The locale is determined by (in order of priority):
1. `I18n.locale` if I18n is available
2. `CashCtrl.configuration.language`
3. Falls back to `"en"`

### Export Formats

Many list endpoints support CSV, Excel, and PDF exports:

```ruby
client.accounts.list_csv
client.accounts.list_xlsx
client.accounts.list_pdf
```

### Error Handling

```ruby
begin
  CashCtrl::Account.find(999999)
rescue CashCtrl::AuthenticationError => e
  puts "Invalid API key"
rescue CashCtrl::NotFoundError => e
  puts "Resource not found"
rescue CashCtrl::ValidationError => e
  puts "Validation failed"
  puts e.errors
rescue CashCtrl::RateLimitError => e
  puts "Too many requests"
rescue CashCtrl::ServerError => e
  puts "Server error (5xx)"
rescue CashCtrl::Error => e
  puts "Generic error"
end
```

### All Available Resources

| Resource | Class |
|----------|-------|
| Accounts | `CashCtrl::Account` |
| Account Banks | `CashCtrl::Account::Bank` |
| Account Categories | `CashCtrl::Account::Category` |
| Cost Centers | `CashCtrl::Account::CostCenter` |
| Currencies | `CashCtrl::Currency` |
| Custom Fields | `CashCtrl::CustomField` |
| Files | `CashCtrl::File` |
| Fiscal Periods | `CashCtrl::FiscalPeriod` |
| History | `CashCtrl::History` |
| Inventory Articles | `CashCtrl::Inventory::Article` |
| Inventory Assets | `CashCtrl::Inventory::Asset` |
| Inventory Units | `CashCtrl::Inventory::Unit` |
| Journal | `CashCtrl::Journal` |
| Locations | `CashCtrl::Location` |
| Orders | `CashCtrl::Order` |
| Organization (logo) | `CashCtrl::Organization` |
| Order Categories | `CashCtrl::Order::Category` |
| Order Documents | `CashCtrl::Order::Document` |
| Persons | `CashCtrl::Person` |
| Person Categories | `CashCtrl::Person::Category` |
| Person Titles | `CashCtrl::Person::Title` |
| Reports | `CashCtrl::Report` |
| Report Collections | `CashCtrl::Report::Collection` |
| Report Elements | `CashCtrl::Report::Element` |
| Roundings | `CashCtrl::Rounding` |
| Salary (all sub-resources) | `CashCtrl::Salary::*` |
| Sequence Numbers | `CashCtrl::SequenceNumber` |
| Settings | `CashCtrl::Setting` |
| Tax Rates | `CashCtrl::Tax` |
| Text Templates | `CashCtrl::Text` |

## API Documentation

For full API documentation, see the [CashCtrl API Reference](https://app.cashctrl.com/static/help/en/api/index.html).

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake test` to run the tests. You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`.

### Model Generator

Model classes are auto-generated from `lib/cashctrl/schema.yml`. The schema defines attributes and their types for each resource.

**Schema format:**

```yaml
account:
  attributes:
    id:
      type: integer
      readonly: true
    number:
      type: string
    name:
      type: string
    opening_amount:
      type: decimal
    created:
      type: datetime
      readonly: true
    is_inactive:
      type: boolean
  belongs_to:
    category: { resource: Account::Category }
  nested:
    attachments: { model: attachment }

person:
  has_many:
    orders: { resource: Order, foreign_key: associate_id }
```

`belongs_to` takes the resource under `CashCtrl::Resources` and uses `<name>_id` as the foreign key. `has_many` names the resource and the foreign key on its records. `nested` types an array attribute, such as journal `items`, with another model from the schema.

**Supported types:**

- `string` - Plain strings (auto-detects localized XML strings)
- `integer` - Integer values
- `decimal` - BigDecimal for monetary values
- `boolean` - Boolean values
- `date` - Date objects
- `datetime` - DateTime objects
- `json` - JSON parsed objects

**Regenerate models after schema changes:**

```bash
ruby lib/generators/model_generator.rb
```

This generates model classes in `lib/cashctrl/models/` with proper type coercion.

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/marcoroth/cashctrl-ruby.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
