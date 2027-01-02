# frozen_string_literal: true

module RuboCop
  module Cop
    module Capybara
      # Cops for the `Capybara/Minitest` department. The department's cops are
      # registered for lazy loading and their files are loaded on demand.
      module Minitest
        extend LazyLoader

        register_cop :CurrentPathAssertion, "#{__dir__}/minitest/current_path_assertion"
      end
    end
  end
end
