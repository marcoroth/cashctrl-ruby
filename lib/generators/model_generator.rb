# frozen_string_literal: true

require "yaml"
require "erb"
require "fileutils"

module CashCtrl
  module Generators
    class ModelGenerator
      def initialize(schema_path:, output_dir:)
        @schema_path = schema_path
        @output_dir = output_dir
        @schema = YAML.load_file(schema_path)
      end

      def generate_all
        FileUtils.mkdir_p(@output_dir)

        @schema.each do |resource_name, config|
          generate_model(resource_name, config)
        end

        generate_loader
      end

      def generate_model(resource_name, config)
        class_name = camelize(resource_name)
        attributes = config["attributes"] || {}

        lines = []
        lines << "# frozen_string_literal: true"
        lines << ""
        lines << "# This file is auto-generated from schema.yml. Do not edit manually."
        lines << ""
        lines << "module CashCtrl"
        lines << "  module Models"
        lines << "    class #{class_name} < Resource"

        attributes.each do |name, attr_config|
          parts = ["attribute :#{name}"]
          parts << "type: :#{attr_config["type"]}" if attr_config["type"]
          parts << "readonly: true" if attr_config["readonly"]
          lines << "      #{parts.join(", ")}"
        end

        (config["belongs_to"] || {}).each do |name, association|
          lines << "      belongs_to :#{name}, resource: \"#{association["resource"]}\""
        end

        (config["has_many"] || {}).each do |name, association|
          lines << "      has_many :#{name}, resource: \"#{association["resource"]}\", foreign_key: :#{association["foreign_key"]}"
        end

        (config["nested"] || {}).each do |name, nested|
          lines << "      nested :#{name}, model: \"#{camelize(nested["model"])}\""
        end

        lines << "    end"
        lines << "  end"
        lines << "end"
        lines << ""

        content = lines.join("\n")
        file_path = ::File.join(@output_dir, "#{resource_name}.rb")
        ::File.write(file_path, content)
        puts "Generated #{file_path}"
      end

      def generate_loader
        lines = []
        lines << "# frozen_string_literal: true"
        lines << ""
        lines << "# Auto-generated loader for all models"
        lines << ""

        @schema.each_key do |resource_name|
          lines << "require_relative \"#{resource_name}\""
        end
        lines << ""

        file_path = ::File.join(@output_dir, "loader.rb")
        ::File.write(file_path, lines.join("\n"))
        puts "Generated #{file_path}"
      end

      private

      def camelize(str)
        str.split("_").map(&:capitalize).join
      end
    end
  end
end

if __FILE__ == $PROGRAM_NAME
  schema_path = File.expand_path("../cashctrl/schema.yml", __dir__)
  output_dir = File.expand_path("../cashctrl/models", __dir__)

  generator = CashCtrl::Generators::ModelGenerator.new(
    schema_path: schema_path,
    output_dir: output_dir
  )
  generator.generate_all
end
