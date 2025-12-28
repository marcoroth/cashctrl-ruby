# frozen_string_literal: true

module Cashctrl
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
end
