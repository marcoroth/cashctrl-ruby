# frozen_string_literal: true

module CashCtrl
  module Resources
    class Report
      class Element < Base
        api_path "report/element"
        model_class Models::ReportElement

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

        def reorder(ids:, target:, before: nil)
          client.post("#{api_path}/reorder.json", api_params(ids: csv(ids), target: target, before: before))
        end
      end
    end
  end
end
