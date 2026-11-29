# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)

require "cashctrl"
require "maxitest/autorun"
require "webmock/minitest"

def stub_cashctrl_request(method, path, response_body:, status: 200)
  stub_request(method, %r{https://testorg\.cashctrl\.com/api/v1/#{Regexp.escape(path)}}).to_return(
    status: status,
    body: response_body.to_json,
    headers: { "Content-Type" => "application/json" }
  )
end

def setup_test_client
  CashCtrl.configure do |config|
    config.org = "testorg"
    config.api_key = "testkey"
  end
end
