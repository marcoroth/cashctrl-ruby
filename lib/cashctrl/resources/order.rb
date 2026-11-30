# frozen_string_literal: true

module CashCtrl
  module Resources
    class Order < Base
      api_path "order"
      model_class Models::Order

      class << self
        def update_status(...)
          new(client).update_status(...)
        end

        def update_recurrence(...)
          new(client).update_recurrence(...)
        end

        def continue(...)
          new(client).continue(...)
        end

        def dossier(id:)
          new(client).dossier(id: id)
        end

        def dossier_add(...)
          new(client).dossier_add(...)
        end

        def dossier_remove(...)
          new(client).dossier_remove(...)
        end

        def update_attachments(...)
          new(client).update_attachments(...)
        end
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

      def continue(ids:, category_id:, associate_id: nil, date: nil, notes: nil, status_id: nil)
        params = api_params(
          ids: csv(ids), category_id: category_id, associate_id: associate_id, date: date, notes: notes,
          status_id: status_id
        )
        client.post("#{api_path}/continue.json", params)
      end

      def dossier(id:)
        client.get("#{api_path}/dossier.json", id: id)
      end

      def dossier_add(group_id:, ids:)
        client.post("#{api_path}/dossier_add.json", groupId: group_id, ids: csv(ids))
      end

      def dossier_remove(group_id:, ids:)
        client.post("#{api_path}/dossier_remove.json", groupId: group_id, ids: csv(ids))
      end

      def update_attachments(id:, file_ids:)
        client.post("#{api_path}/update_attachments.json", id: id, fileIds: csv(file_ids))
      end
    end
  end
end
