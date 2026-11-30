# frozen_string_literal: true

module CashCtrl
  module Resources
    class CashCtrlFile < Base
      api_path "file"
      model_class Models::File

      MIME_TYPES = {
        ".csv" => "text/csv",
        ".gif" => "image/gif",
        ".heic" => "image/heic",
        ".jpeg" => "image/jpeg",
        ".jpg" => "image/jpeg",
        ".pdf" => "application/pdf",
        ".png" => "image/png",
        ".txt" => "text/plain",
        ".vcf" => "text/vcard",
        ".xls" => "application/vnd.ms-excel",
        ".xlsx" => "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        ".xml" => "application/xml",
        ".zip" => "application/zip",
      }.freeze

      class << self
        def get(id:)
          new(client).get(id: id)
        end

        def prepare(...)
          new(client).prepare(...)
        end

        def upload(...)
          new(client).upload(...)
        end

        def persist(ids:)
          new(client).persist(ids: ids)
        end

        def categorize(ids:, target:)
          new(client).categorize(ids: ids, target: target)
        end

        def empty_archive
          new(client).empty_archive
        end

        def restore(ids:)
          new(client).restore(ids: ids)
        end

        def mime_type_for(name)
          MIME_TYPES.fetch(::File.extname(name.to_s).downcase, "application/octet-stream")
        end
      end

      def get(id:)
        client.get_raw("#{api_path}/get", id: id)
      end

      def prepare(files: nil, name: nil, mime_type: nil, category_id: nil, size: nil)
        files ||= [{ name: name, mime_type: mime_type, category_id: category_id, size: size }]

        payload = files.map do |file|
          {
            name: file[:name],
            mimeType: file[:mime_type] || self.class.mime_type_for(file[:name]),
            categoryId: file[:category_id],
            size: file[:size],
          }.compact
        end

        client.post("#{api_path}/prepare.json", files: payload)
      end

      def upload(file, name: nil, mime_type: nil, category_id: nil, persist: true)
        content = file.respond_to?(:read) ? file.read : ::File.binread(file)
        name ||= file.respond_to?(:path) ? ::File.basename(file.path) : ::File.basename(file.to_s)
        mime_type ||= self.class.mime_type_for(name)

        prepared = prepare(name: name, mime_type: mime_type, category_id: category_id, size: content.bytesize)
        entry = Array(prepared["data"]).first || raise(Error, "CashCtrl did not return an upload URL")

        client.put_raw(entry["writeUrl"], content, content_type: mime_type)
        persist(ids: entry["fileId"]) if persist

        entry["fileId"]
      end

      def persist(ids:)
        ids_param = Array(ids).join(",")
        client.post("#{api_path}/persist.json", ids: ids_param)
      end

      def categorize(ids:, target:)
        ids_param = Array(ids).join(",")
        client.post("#{api_path}/categorize.json", ids: ids_param, target: target)
      end

      def empty_archive
        client.post("#{api_path}/empty_archive.json")
      end

      def restore(ids:)
        ids_param = Array(ids).join(",")
        client.post("#{api_path}/restore.json", ids: ids_param)
      end
    end
  end
end
