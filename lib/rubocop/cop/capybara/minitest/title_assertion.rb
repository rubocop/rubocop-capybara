# frozen_string_literal: true

module RuboCop
  module Cop
    module Capybara
      module Minitest
        # Checks for Minitest assertions on `page.title`.
        #
        # Capybara's `assert_title` should be used instead, since it uses
        # https://github.com/teamcapybara/capybara/blob/master/README.md#asynchronous-javascript-ajax-and-friends[Capybara's waiting functionality]
        # which ensures that preceding actions (like `click_link`) have
        # completed.
        #
        # This cop does not autocorrect assertions with a custom message.
        #
        # @safety
        #   This cop's autocorrection is unsafe because `assert_title` waits
        #   for the title to match and normalizes whitespace in the title,
        #   unlike a direct assertion on `page.title`.
        #
        # @example
        #   # bad
        #   assert_equal 'Dashboard', page.title
        #   assert_includes page.title, 'Dashboard'
        #   assert_match /Dashboard/, page.title
        #
        #   # good
        #   assert_title 'Dashboard', exact: true
        #   assert_title 'Dashboard'
        #   assert_title /Dashboard/
        #
        class TitleAssertion < RuboCop::Cop::Base
          extend AutoCorrector

          MSG = 'Use `assert_title` instead of `%<method>s` with `page.title`.'
          RESTRICT_ON_SEND = %i[
            assert_equal assert_includes assert_match
          ].freeze

          # @!method page_title?(node)
          def_node_matcher :page_title?, <<~PATTERN
            (call (call {nil? self} :page) :title)
          PATTERN

          # @!method title_assertion(node)
          def_node_matcher :title_assertion, <<~PATTERN
            {
              (send nil? :assert_equal $_ #page_title? $...)
              (send nil? :assert_includes #page_title? $_ $...)
              (send nil? :assert_match $_ #page_title? $...)
            }
          PATTERN

          def on_send(node)
            title_assertion(node) do |expected, rest|
              message = format(MSG, method: node.method_name)
              add_offense(node, message: message) do |corrector|
                next unless rest.empty?

                autocorrect(corrector, node, expected)
              end
            end
          end
          alias on_csend on_send

          private

          def autocorrect(corrector, node, expected)
            arguments = expected.source
            arguments += ', exact: true' if node.method?(:assert_equal)

            first, *, last = node.arguments
            range = first.source_range.join(last.source_range)

            corrector.replace(node.loc.selector, 'assert_title')
            corrector.replace(range, arguments)
          end
        end
      end
    end
  end
end
