# frozen_string_literal: true

module Cashctrl
  module Resources
    class Report
      class Element < Base
        api_path "report/element"
        model_class Models::ReportElement

        class << self
          def list
            raise NotImplementedError, "Report::Element does not support list"
          end

          def data(id:, **params)
            client.get("#{api_path}/data.json", { id: id, **params })
          end

          def data_html(id:, **params)
            client.get_raw("#{api_path}/data.html", { id: id, **params })
          end

          def meta(id:)
            client.get("#{api_path}/meta.json", id: id)
          end

          def download_pdf(id:, **params)
            client.get_raw("#{api_path}/download.pdf", { id: id, **params })
          end

          def download_csv(id:, **params)
            client.get_raw("#{api_path}/download.csv", { id: id, **params })
          end

          def download_xlsx(id:, **params)
            client.get_raw("#{api_path}/download.xlsx", { id: id, **params })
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
          client.get("#{api_path}/data.json", { id: id, **params })
        end

        def data_html(id:, **params)
          client.get_raw("#{api_path}/data.html", { id: id, **params })
        end

        def meta(id:)
          client.get("#{api_path}/meta.json", id: id)
        end

        def download_pdf(id:, **params)
          client.get_raw("#{api_path}/download.pdf", { id: id, **params })
        end

        def download_csv(id:, **params)
          client.get_raw("#{api_path}/download.csv", { id: id, **params })
        end

        def download_xlsx(id:, **params)
          client.get_raw("#{api_path}/download.xlsx", { id: id, **params })
        end

        def reorder(ids:)
          ids_param = Array(ids).join(",")
          client.post("#{api_path}/reorder.json", ids: ids_param)
        end
      end
    end
  end
end
