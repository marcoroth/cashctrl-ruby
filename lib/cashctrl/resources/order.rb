# frozen_string_literal: true

module Cashctrl
  module Resources
    class Order < Base
      api_path "order"
      model_class Models::Order

      class << self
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

        def continue(id:)
          client.post("#{api_path}/continue.json", id: id)
        end

        def dossier(id:)
          client.get("#{api_path}/dossier.json", id: id)
        end

        def dossier_add(id:, dossier_ids:)
          dossier_ids_param = Array(dossier_ids).join(",")
          client.post("#{api_path}/dossier_add.json", id: id, dossierIds: dossier_ids_param)
        end

        def dossier_remove(id:, dossier_ids:)
          dossier_ids_param = Array(dossier_ids).join(",")
          client.post("#{api_path}/dossier_remove.json", id: id, dossierIds: dossier_ids_param)
        end

        def update_attachments(id:, file_ids:)
          file_ids_param = Array(file_ids).join(",")
          client.post("#{api_path}/update_attachments.json", id: id, fileIds: file_ids_param)
        end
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

      def continue(id:)
        client.post("#{api_path}/continue.json", id: id)
      end

      def dossier(id:)
        client.get("#{api_path}/dossier.json", id: id)
      end

      def dossier_add(id:, dossier_ids:)
        dossier_ids_param = Array(dossier_ids).join(",")
        client.post("#{api_path}/dossier_add.json", id: id, dossierIds: dossier_ids_param)
      end

      def dossier_remove(id:, dossier_ids:)
        dossier_ids_param = Array(dossier_ids).join(",")
        client.post("#{api_path}/dossier_remove.json", id: id, dossierIds: dossier_ids_param)
      end

      def update_attachments(id:, file_ids:)
        file_ids_param = Array(file_ids).join(",")
        client.post("#{api_path}/update_attachments.json", id: id, fileIds: file_ids_param)
      end
    end
  end
end
