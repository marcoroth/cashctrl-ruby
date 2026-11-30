# frozen_string_literal: true

require "test_helper"

class SalaryTest < Minitest::Spec
  before do
    setup_test_client
  end

  after do
    CashCtrl.reset!
  end

  def stub_json_post(path, body)
    stub_request(:post, "https://testorg.cashctrl.com/api/v1/#{path}")
      .with(body: hash_including(body))
      .to_return(
        status: 200,
        body: { "success" => true }.to_json,
        headers: { "Content-Type" => "application/json" }
      )
  end

  def stub_raw_get(path, query, body)
    stub_request(:get, "https://testorg.cashctrl.com/api/v1/#{path}")
      .with(query: hash_including(query))
      .to_return(status: 200, body: body)
  end

  describe "Salary::Statement" do
    it "updates the status of statements" do
      stub = stub_json_post("salary/statement/update_status.json", "ids" => "1,2", "statusId" => "3")

      result = CashCtrl::Resources::Salary::Statement.update_status(ids: [1, 2], status_id: 3)

      assert result["success"]
      assert_requested stub
    end

    it "updates multiple statements" do
      stub = stub_json_post(
        "salary/statement/update_multiple.json",
        "ids" => "1,2",
        "statusId" => "3",
        "datePayment" => "2028-01-25"
      )

      result = CashCtrl::Resources::Salary::Statement.update_multiple(ids: [1, 2], status_id: 3, date_payment: "2028-01-25")

      assert result["success"]
      assert_requested stub
    end

    it "calculates a statement" do
      stub = stub_json_post(
        "salary/statement/calculate.json",
        "personId" => "5",
        "templateId" => "2",
        "date" => "2028-01-31",
        "types" => [{ typeId: 1 }].to_json
      )

      result = CashCtrl::Resources::Salary::Statement.calculate(
        person_id: 5,
        template_id: 2,
        date: "2028-01-31",
        types: [{ typeId: 1 }]
      )

      assert result["success"]
      assert_requested stub
    end

    it "updates statement attachments" do
      stub = stub_json_post("salary/statement/update_attachments.json", "id" => "1", "fileIds" => "5,6")

      result = CashCtrl::Resources::Salary::Statement.update_attachments(id: 1, file_ids: [5, 6])

      assert result["success"]
      assert_requested stub
    end
  end

  describe "Salary::Document" do
    it "reads statements as PDF" do
      stub = stub_raw_get("salary/document/read.pdf", { "ids" => "1,2" }, "%PDF-1.4")

      assert_equal "%PDF-1.4", CashCtrl::Resources::Salary::Document.read_pdf(ids: [1, 2])
      assert_requested stub
    end

    it "reads statements as ZIP" do
      stub = stub_raw_get("salary/document/read.zip", { "ids" => "1" }, "PK")

      assert_equal "PK", CashCtrl::Resources::Salary::Document.read_zip(ids: 1)
      assert_requested stub
    end

    it "mails statements" do
      stub = stub_json_post(
        "salary/document/mail.json",
        "statementIds" => "1,2",
        "mailFrom" => "hr@example.com",
        "mailSubject" => "Payslip",
        "mailText" => "Attached",
        "sentStatusId" => "4"
      )

      result = CashCtrl::Resources::Salary::Document.mail(
        statement_ids: [1, 2],
        mail_from: "hr@example.com",
        mail_subject: "Payslip",
        mail_text: "Attached",
        sent_status_id: 4
      )

      assert result["success"]
      assert_requested stub
    end
  end

  describe "Salary::Certificate::Document" do
    it "reads certificates as PDF" do
      stub = stub_raw_get("salary/certificate/document/read.pdf", { "ids" => "1,2" }, "%PDF-1.4")

      assert_equal "%PDF-1.4", CashCtrl::Resources::Salary::Certificate::Document.read_pdf(ids: [1, 2])
      assert_requested stub
    end

    it "mails certificates" do
      stub = stub_json_post(
        "salary/certificate/document/mail.json",
        "certificateIds" => "7",
        "mailFrom" => "hr@example.com",
        "mailSubject" => "Certificate",
        "mailText" => "Attached",
        "mailTo" => "employee@example.com"
      )

      result = CashCtrl::Resources::Salary::Certificate::Document.mail(
        certificate_ids: 7,
        mail_from: "hr@example.com",
        mail_subject: "Certificate",
        mail_text: "Attached",
        mail_to: "employee@example.com"
      )

      assert result["success"]
      assert_requested stub
    end
  end

  describe "Salary::Payment" do
    it "downloads a payment file" do
      stub = stub_raw_get(
        "salary/payment/download",
        { "statementIds" => "1,2", "date" => "2028-01-25", "type" => "PAIN" },
        "<Document/>"
      )

      file = CashCtrl::Resources::Salary::Payment.download(statement_ids: [1, 2], date: "2028-01-25", type: "PAIN")

      assert_equal "<Document/>", file
      assert_requested stub
    end
  end
end
