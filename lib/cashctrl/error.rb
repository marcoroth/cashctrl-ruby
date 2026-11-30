# frozen_string_literal: true

module CashCtrl
  class Error < StandardError
    attr_reader :response

    def initialize(message = nil, response: nil)
      @response = response
      super(message)
    end
  end

  class ConfigurationError < Error; end
  class AuthenticationError < Error; end
  class PermissionError < Error; end
  class NotFoundError < Error; end
  class RateLimitError < Error; end
  class ServerError < Error; end

  class ValidationError < Error
    attr_reader :errors
    attr_accessor :record

    def initialize(message = nil, errors: [], response: nil)
      @errors = errors
      super(message, response: response)
    end
  end
end
