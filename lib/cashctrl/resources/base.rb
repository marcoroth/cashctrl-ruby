# frozen_string_literal: true

module CashCtrl
  module Resources
    class Base
      PAGE_SIZE = 100

      class << self
        def api_path(path = nil)
          if path
            @api_path = path
          else
            @api_path
          end
        end

        def model_class(klass = nil)
          if klass
            @model_class = klass
          else
            @model_class || Resource
          end
        end

        def client
          CashCtrl.client
        end

        def list(**params)
          response = client.get("#{api_path}/list.json", params)
          Collection.from_response(response, resource_class: model_class)
        end

        def all(**params)
          new(client).all(**params)
        end

        def read(id:)
          response = client.get("#{api_path}/read.json", id: id)
          model_class.from_response(response)
        end

        def find(id)
          read(id: id)
        end

        def create(**params)
          response = client.post("#{api_path}/create.json", params)
          wrap_response(response)
        end

        def update(id:, **params)
          response = client.post("#{api_path}/update.json", { id: id, **params })
          wrap_response(response)
        end

        def delete(ids:)
          ids_param = Array(ids).join(",")
          client.post("#{api_path}/delete.json", ids: ids_param)
        end

        def first
          list.first
        end

        def last
          list.last
        end

        private

        def wrap_response(response)
          return response unless response.is_a?(Hash) && response["data"]

          if response["data"].is_a?(Array)
            Collection.from_response(response, resource_class: model_class)
          else
            model_class.from_response(response["data"])
          end
        end
      end

      attr_reader :client

      def initialize(client)
        @client = client
      end

      def api_path
        self.class.api_path
      end

      def model_class
        self.class.model_class
      end

      def list(**params)
        response = client.get("#{api_path}/list.json", params)
        Collection.from_response(response, resource_class: model_class)
      end

      def all(**params)
        return list(**params) unless method(:list).owner == Base

        page_size = params.fetch(:limit, PAGE_SIZE)
        start = params.fetch(:start, 0)
        data = []
        response = nil

        loop do
          response = client.get("#{api_path}/list.json", params.merge(start: start, limit: page_size))
          page = response["data"] || []
          data.concat(page)
          start += page.size

          break if page.size < page_size || data.size >= response["total"].to_i
        end

        Collection.from_response(response.merge("data" => data, "total" => data.size), resource_class: model_class)
      end

      def read(id:)
        response = client.get("#{api_path}/read.json", id: id)
        model_class.from_response(response)
      end

      def find(id)
        read(id: id)
      end

      def create(**params)
        response = client.post("#{api_path}/create.json", params)
        wrap_response(response)
      end

      def update(id:, **params)
        response = client.post("#{api_path}/update.json", { id: id, **params })
        wrap_response(response)
      end

      def delete(ids:)
        ids_param = Array(ids).join(",")
        client.post("#{api_path}/delete.json", ids: ids_param)
      end

      def first
        list.first
      end

      def last
        list.last
      end

      def list_csv(**params)
        client.get_raw("#{api_path}/list.csv", params)
      end

      def list_xlsx(**params)
        client.get_raw("#{api_path}/list.xlsx", params)
      end

      def list_pdf(**params)
        client.get_raw("#{api_path}/list.pdf", params)
      end

      private

      def api_params(**params)
        params.compact.transform_keys { |key| key.to_s.gsub(/_([a-z])/) { Regexp.last_match(1).upcase } }
      end

      def csv(values)
        Array(values).join(",")
      end

      def wrap_response(response)
        return response unless response.is_a?(Hash) && response["data"]

        if response["data"].is_a?(Array)
          Collection.from_response(response, resource_class: model_class)
        else
          model_class.from_response(response["data"])
        end
      end
    end
  end
end
