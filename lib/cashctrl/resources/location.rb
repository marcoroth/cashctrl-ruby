# frozen_string_literal: true

module Cashctrl
  module Resources
    class Location < Base
      api_path "location"
      model_class Models::Location
    end
  end
end
