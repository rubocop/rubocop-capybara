# frozen_string_literal: true

module RuboCop
  module Cop
    module Capybara
      module Minitest
        # Checks for Minitest assertions on Capybara's `current_path`.
        #
        # Capybara's `assert_current_path` should be used instead, since it uses
        # https://github.com/teamcapybara/capybara/blob/master/README.md#asynchronous-javascript-ajax-and-friends[Capybara's waiting functionality]
        # which ensures that preceding actions (like `click_link`) have
        # completed.
        #
        # This cop does not autocorrect assertions with a custom message,
        # or `assert_match` without a regexp literal.
        #
        # @safety
        #   This cop's autocorrection is unsafe because `assert_current_path`
        #   waits for the path to match, and compares a full URL instead of
        #   a path when the expected string includes a host.
        #
        # @example
        #   # bad
        #   assert_equal '/projects', current_path
        #   assert_equal '/projects', page.current_path
        #   assert_match %r{/projects}, current_path
        #
        #   # good
        #   assert_current_path '/projects', ignore_query: true
        #   assert_current_path %r{/projects}, ignore_query: true
        #
        class CurrentPathAssertion < RuboCop::Cop::Base
          extend AutoCorrector

          MSG = 'Use `assert_current_path` instead of `%<method>s` with ' \
                '`current_path`.'
          RESTRICT_ON_SEND = %i[assert_equal assert_match].freeze

          # @!method current_path?(node)
          def_node_matcher :current_path?, <<~PATTERN
            (send {nil? (send nil? :page)} :current_path)
          PATTERN

          # @!method current_path_assertion(node)
          def_node_matcher :current_path_assertion, <<~PATTERN
            {
              (send nil? {:assert_equal :assert_match} $_ #current_path? $...)
              (send nil? :assert_equal #current_path? $_ $...)
            }
          PATTERN

          def on_send(node)
            current_path_assertion(node) do |expected, message|
              offense = format(MSG, method: node.method_name)
              add_offense(node, message: offense) do |corrector|
                # A string given to `assert_match` matches any substring.
                next unless message.empty?
                next if node.method?(:assert_match) && !expected.regexp_type?

                autocorrect(corrector, node, expected)
              end
            end
          end

          private

          def autocorrect(corrector, node, expected)
            range = node.first_argument.source_range.join(
              node.last_argument.source_range
            )

            corrector.replace(node.loc.selector, 'assert_current_path')
            corrector.replace(range, "#{expected.source}, ignore_query: true")
          end
        end
      end
    end
  end
end
