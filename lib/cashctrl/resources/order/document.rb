# frozen_string_literal: true

module CashCtrl
  module Resources
    class Order
      class Document < Base
        api_path "order/document"
        model_class Models::OrderDocument

        class << self
          def read_pdf(...)
            new(client).read_pdf(...)
          end

          def read_zip(...)
            new(client).read_zip(...)
          end

          def mail(...)
            new(client).mail(...)
          end
        end

        def read_pdf(ids:)
          client.get_raw("#{api_path}/read.pdf", ids: csv(ids))
        end

        def read_zip(ids:)
          client.get_raw("#{api_path}/read.zip", ids: csv(ids))
        end

        def mail(order_ids:, mail_from:, mail_subject:, mail_text:, mail_to: nil, mail_cc: nil, mail_bcc: nil,
                 is_copy_to_me: nil, sent_status_id: nil)
          params = api_params(
            order_ids: csv(order_ids), mail_from: mail_from, mail_subject: mail_subject, mail_text: mail_text,
            mail_to: mail_to, mail_cc: mail_cc, mail_bcc: mail_bcc, is_copy_to_me: is_copy_to_me,
            sent_status_id: sent_status_id
          )
          client.post("#{api_path}/mail.json", params)
        end
      end
    end
  end
end
