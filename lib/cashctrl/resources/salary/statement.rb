# frozen_string_literal: true

module CashCtrl
  module Resources
    module Salary
      class Statement < Base
        api_path "salary/statement"
        model_class Models::SalaryStatement

        class << self
          def update_multiple(ids:, **params)
            ids_param = Array(ids).join(",")
            client.post("#{api_path}/update_multiple.json", { ids: ids_param, **params })
          end

          def update_status(id:, status:)
            client.post("#{api_path}/update_status.json", id: id, status: status)
          end

          def update_recurrence(id:, recurrence: nil, start_date: nil, end_date: nil, days_before: nil, notify_type: nil, notify_person_id: nil, notify_user_id: nil, notify_email: nil)
            params = { id: id }
            params[:recurrence] = recurrence if recurrence
            params[:startDate] = start_date if start_date
            params[:endDate] = end_date if end_date
            params[:daysBefore] = days_before if days_before
            params[:notifyType] = notify_type if notify_type
            params[:notifyPersonId] = notify_person_id if notify_person_id
            params[:notifyUserId] = notify_user_id if notify_user_id
            params[:notifyEmail] = notify_email if notify_email
            client.post("#{api_path}/update_recurrence.json", params)
          end

          def calculate(id:)
            client.post("#{api_path}/calculate.json", id: id)
          end

          def update_attachments(id:, file_ids:)
            file_ids_param = Array(file_ids).join(",")
            client.post("#{api_path}/update_attachments.json", id: id, fileIds: file_ids_param)
          end
        end

        def update_multiple(ids:, **params)
          ids_param = Array(ids).join(",")
          client.post("#{api_path}/update_multiple.json", { ids: ids_param, **params })
        end

        def update_status(id:, status:)
          client.post("#{api_path}/update_status.json", id: id, status: status)
        end

        def update_recurrence(id:, recurrence: nil, start_date: nil, end_date: nil, days_before: nil,
                              notify_type: nil, notify_person_id: nil, notify_user_id: nil, notify_email: nil)
          params = { id: id }
          params[:recurrence] = recurrence if recurrence
          params[:startDate] = start_date if start_date
          params[:endDate] = end_date if end_date
          params[:daysBefore] = days_before if days_before
          params[:notifyType] = notify_type if notify_type
          params[:notifyPersonId] = notify_person_id if notify_person_id
          params[:notifyUserId] = notify_user_id if notify_user_id
          params[:notifyEmail] = notify_email if notify_email
          client.post("#{api_path}/update_recurrence.json", params)
        end

        def calculate(id:)
          client.post("#{api_path}/calculate.json", id: id)
        end

        def update_attachments(id:, file_ids:)
          file_ids_param = Array(file_ids).join(",")
          client.post("#{api_path}/update_attachments.json", id: id, fileIds: file_ids_param)
        end
      end
    end
  end
end
