# frozen_string_literal: true

module CashCtrl
  module Resources
    module Salary
      class Certificate
        class Document < Base
          api_path "salary/certificate/document"
          model_class Models::CertificateDocument

          class << self
            def list
              raise NotImplementedError, "Salary::Certificate::Document does not support list"
            end

            def create(**params)
              raise NotImplementedError, "Salary::Certificate::Document does not support create"
            end

            def update(id:, **params)
              raise NotImplementedError, "Salary::Certificate::Document does not support update"
            end

            def delete(ids:)
              raise NotImplementedError, "Salary::Certificate::Document does not support delete"
            end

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

          def list
            raise NotImplementedError, "Salary::Certificate::Document does not support list"
          end

          def create(**params)
            raise NotImplementedError, "Salary::Certificate::Document does not support create"
          end

          def update(id:, **params)
            raise NotImplementedError, "Salary::Certificate::Document does not support update"
          end

          def delete(ids:)
            raise NotImplementedError, "Salary::Certificate::Document does not support delete"
          end

          def read_pdf(ids:)
            client.get_raw("#{api_path}/read.pdf", ids: csv(ids))
          end

          def read_zip(ids:)
            client.get_raw("#{api_path}/read.zip", ids: csv(ids))
          end

          def mail(certificate_ids:, mail_from:, mail_subject:, mail_text:, mail_to: nil, mail_cc: nil, mail_bcc: nil,
                   is_copy_to_me: nil)
            params = api_params(
              certificate_ids: csv(certificate_ids), mail_from: mail_from, mail_subject: mail_subject, mail_text: mail_text,
              mail_to: mail_to, mail_cc: mail_cc, mail_bcc: mail_bcc, is_copy_to_me: is_copy_to_me
            )
            client.post("#{api_path}/mail.json", params)
          end
        end
      end
    end
  end
end
