# frozen_string_literal: true

module CashCtrl
  module Resources
    class Order
      class Document < Base
        api_path "order/document"
        model_class Models::OrderDocument

        class << self
          def read_pdf(id:)
            client.get_raw("#{api_path}/read.pdf", id: id)
          end

          def read_zip(id:)
            client.get_raw("#{api_path}/read.zip", id: id)
          end

          def mail(id:, recipient_email:, **params)
            client.post("#{api_path}/mail.json", { id: id, recipientEmail: recipient_email, **params })
          end
        end

        def read_pdf(id:)
          client.get_raw("#{api_path}/read.pdf", id: id)
        end

        def read_zip(id:)
          client.get_raw("#{api_path}/read.zip", id: id)
        end

        def mail(id:, recipient_email:, **params)
          client.post("#{api_path}/mail.json", { id: id, recipientEmail: recipient_email, **params })
        end
      end
    end
  end
end
