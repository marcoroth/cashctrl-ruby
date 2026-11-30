# frozen_string_literal: true

module CashCtrl
  module Resources
    module Salary
      class Statement < Base
        api_path "salary/statement"
        model_class Models::SalaryStatement

        class << self
          def update_multiple(...)
            new(client).update_multiple(...)
          end

          def update_status(...)
            new(client).update_status(...)
          end

          def update_recurrence(...)
            new(client).update_recurrence(...)
          end

          def calculate(...)
            new(client).calculate(...)
          end

          def update_attachments(...)
            new(client).update_attachments(...)
          end
        end

        def update_multiple(ids:, **params)
          client.post("#{api_path}/update_multiple.json", api_params(ids: csv(ids), **params))
        end

        def update_status(ids:, status_id:)
          client.post("#{api_path}/update_status.json", ids: csv(ids), statusId: status_id)
        end

        def update_recurrence(id:, recurrence: nil, start_date: nil, end_date: nil, days_before: nil,
                              notify_type: nil, notify_person_id: nil, notify_user_id: nil, notify_email: nil)
          params = api_params(
            id: id, recurrence: recurrence, start_date: start_date, end_date: end_date, days_before: days_before,
            notify_type: notify_type, notify_person_id: notify_person_id, notify_user_id: notify_user_id,
            notify_email: notify_email
          )
          client.post("#{api_path}/update_recurrence.json", params)
        end

        def calculate(person_id: nil, id: nil, template_id: nil, date: nil, date_payment: nil, currency_id: nil,
                      types: nil, values_local: nil, custom: nil, recalculate: nil)
          params = api_params(
            person_id: person_id, id: id, template_id: template_id, date: date, date_payment: date_payment,
            currency_id: currency_id, types: types, values_local: values_local, custom: custom,
            recalculate: recalculate
          )
          client.post("#{api_path}/calculate.json", params)
        end

        def update_attachments(id:, file_ids:)
          client.post("#{api_path}/update_attachments.json", id: id, fileIds: csv(file_ids))
        end
      end
    end
  end
end
