# frozen_string_literal: true

module CashCtrl
  module Resources
    class Report
      class Collection < Base
        api_path "report/collection"
        model_class Models::ReportCollection

        def list
          raise NotImplementedError, "Report::Collection does not support list"
        end

        def meta(id:, **params)
          client.get("#{api_path}/meta.json", api_params(collection_id: id, **params))
        end

        def download_pdf(id:, **params)
          client.get_raw("#{api_path}/download.pdf", api_params(collection_id: id, **params))
        end

        def download_csv(id:, **params)
          client.get_raw("#{api_path}/download.csv", api_params(collection_id: id, **params))
        end

        def download_xlsx(id:, **params)
          client.get_raw("#{api_path}/download.xlsx", api_params(collection_id: id, **params))
        end

        def download_annual_report(fiscal_period_id: nil)
          client.get_raw("#{api_path}/download_annualreport.pdf", api_params(fiscal_period_id: fiscal_period_id))
        end

        def reorder(ids:, target:, before: nil)
          client.post("#{api_path}/reorder.json", api_params(ids: csv(ids), target: target, before: before))
        end
      end
    end
  end
end
