# frozen_string_literal: true

module CashCtrl
  module Resources
    class Report
      class Element < Base
        api_path "report/element"
        model_class Models::ReportElement

        class << self
          def list
            raise NotImplementedError, "Report::Element does not support list"
          end

          def data(...)
            new(client).data(...)
          end

          def data_html(...)
            new(client).data_html(...)
          end

          def meta(...)
            new(client).meta(...)
          end

          def download_pdf(...)
            new(client).download_pdf(...)
          end

          def download_csv(...)
            new(client).download_csv(...)
          end

          def download_xlsx(...)
            new(client).download_xlsx(...)
          end

          def download_xml(...)
            new(client).download_xml(...)
          end

          def reorder(ids:)
            ids_param = Array(ids).join(",")
            client.post("#{api_path}/reorder.json", ids: ids_param)
          end
        end

        def list
          raise NotImplementedError, "Report::Element does not support list"
        end

        def data(id:, **params)
          client.get("#{api_path}/data.json", api_params(element_id: id, **params))
        end

        def data_html(id:, **params)
          client.get_raw("#{api_path}/data.html", api_params(element_id: id, **params))
        end

        def meta(id:, **params)
          client.get("#{api_path}/meta.json", api_params(element_id: id, **params))
        end

        def download_pdf(id:, **params)
          client.get_raw("#{api_path}/download.pdf", api_params(element_id: id, **params))
        end

        def download_csv(id:, **params)
          client.get_raw("#{api_path}/download.csv", api_params(element_id: id, **params))
        end

        def download_xlsx(id:, **params)
          client.get_raw("#{api_path}/download.xlsx", api_params(element_id: id, **params))
        end

        def download_xml(id:, **params)
          client.get_raw("#{api_path}/download.xml", api_params(element_id: id, **params))
        end

        def reorder(ids:)
          ids_param = Array(ids).join(",")
          client.post("#{api_path}/reorder.json", ids: ids_param)
        end
      end
    end
  end
end
