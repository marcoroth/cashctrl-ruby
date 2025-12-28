# frozen_string_literal: true

require "ruby_llm"
require_relative "mcp/tool_generator"
require_relative "mcp/server"

module Cashctrl
  module MCP
    class << self
      def tools
        @tools ||= ToolGenerator.generate_all
      end

      def server
        @server ||= Server.new(tools)
      end
    end
  end
end
