# frozen_string_literal: true

module CashCtrl
  module Resources
    class Report
      class Collection < Base
        api_path "report/collection"
        model_class Models::ReportCollection

        class << self
          def list
            raise NotImplementedError, "Report::Collection does not support list"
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

          def download_annual_report(id:, **params)
            client.get_raw("#{api_path}/download_annualreport.pdf", { id: id, **params })
          end

          def reorder(ids:)
            ids_param = Array(ids).join(",")
            client.post("#{api_path}/reorder.json", ids: ids_param)
          end
        end

        def list
          raise NotImplementedError, "Report::Collection does not support list"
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

        def download_annual_report(id:, **params)
          client.get_raw("#{api_path}/download_annualreport.pdf", { id: id, **params })
        end

        def reorder(ids:)
          ids_param = Array(ids).join(",")
          client.post("#{api_path}/reorder.json", ids: ids_param)
        end
      end
    end
  end
end
