# frozen_string_literal: true

module CashCtrl
  module Resources
    module Attachments
      def update_attachments(id:, file_ids:)
        client.post("#{api_path}/update_attachments.json", id: id, fileIds: csv(file_ids))
      end

      def add_attachments(id:, file_ids:)
        response = client.get("#{api_path}/read.json", id: id)
        existing = Array(response.dig("data", "attachments")).map { |attachment| attachment["fileId"] }

        update_attachments(id: id, file_ids: (existing + Array(file_ids)).uniq)
      end

      def attach(id, *files)
        add_attachments(id: id, file_ids: files.flatten.map { |file| attachment_file_id(file) })
      end

      private

      def attachment_file_id(file)
        case file
        when Integer then file
        when Models::File then file.id
        else File.with_client(client).upload(file)
        end
      end
    end
  end
end
