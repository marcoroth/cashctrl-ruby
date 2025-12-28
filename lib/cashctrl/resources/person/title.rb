# frozen_string_literal: true

module Cashctrl
  module Resources
    class Person
      class Title < Base
        api_path "person/title"
        model_class Models::Title
      end
    end
  end
end
