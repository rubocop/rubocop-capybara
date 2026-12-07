# frozen_string_literal: true

module RuboCop
  module Cop
    module Capybara
      module RSpec
        # Enforces use of `have_no_*` or `not_to` for negated expectations.
        #
        # With either style, double negations like `not_to have_no_css` are
        # replaced with the positive form `to have_css`.
        #
        # @example EnforcedStyle: have_no (default)
        #   # bad
        #   expect(page).not_to have_selector 'a'
        #   expect(page).not_to have_css('a')
        #
        #   # good
        #   expect(page).to have_no_selector 'a'
        #   expect(page).to have_no_css('a')
        #
        #   # bad
        #   expect(page).not_to have_no_css('a')
        #
        #   # good
        #   expect(page).to have_css('a')
        #
        # @example EnforcedStyle: not_to
        #   # bad
        #   expect(page).to have_no_selector 'a'
        #   expect(page).to have_no_css('a')
        #
        #   # good
        #   expect(page).not_to have_selector 'a'
        #   expect(page).not_to have_css('a')
        #
        #   # bad
        #   expect(page).not_to have_no_css('a')
        #
        #   # good
        #   expect(page).to have_css('a')
        #
        class NegationMatcher < RuboCop::Cop::Base
          extend AutoCorrector
          include ConfigurableEnforcedStyle
          include CapybaraHelp

          MSG = 'Use `expect(...).%<runner>s %<matcher>s`.'
          RESTRICT_ON_SEND = (POSITIVE_MATCHERS + NEGATIVE_MATCHERS).freeze

          # @!method not_to?(node)
          def_node_matcher :not_to?, <<~PATTERN
            (send ... {:not_to :to_not}
              (send nil? %POSITIVE_MATCHERS ...))
          PATTERN

          # @!method have_no?(node)
          def_node_matcher :have_no?, <<~PATTERN
            (send ... :to
              (send nil? %NEGATIVE_MATCHERS ...))
          PATTERN

          # @!method double_negation?(node)
          def_node_matcher :double_negation?, <<~PATTERN
            (send ... {:not_to :to_not}
              (send nil? %NEGATIVE_MATCHERS ...))
          PATTERN

          def on_send(node)
            return unless node.arguments?

            if double_negation?(node.parent)
              register_offense(node, 'to', positive_matcher(node.method_name))
            elsif offense?(node)
              register_offense(node, replaced_runner,
                               replaced_matcher(node.method_name.to_s))
            end
          end

          private

          def offense?(node)
            (style == :have_no && not_to?(node.parent)) ||
              (style == :not_to && have_no?(node.parent))
          end

          def register_offense(node, runner, matcher)
            message = format(MSG, runner: runner, matcher: matcher)
            add_offense(offense_range(node), message: message) do |corrector|
              corrector.replace(node.parent.loc.selector, runner)
              corrector.replace(node.loc.selector, matcher)
            end
          end

          def offense_range(node)
            node.parent.loc.selector.with(end_pos: node.loc.selector.end_pos)
          end

          def replaced_runner
            case style
            when :have_no
              'to'
            when :not_to
              'not_to'
            end
          end

          def positive_matcher(matcher)
            matcher.to_s.sub('have_no_', 'have_')
          end

          def replaced_matcher(matcher)
            case style
            when :have_no
              matcher.sub('have_', 'have_no_')
            when :not_to
              matcher.sub('have_no_', 'have_')
            end
          end
        end
      end
    end
  end
end
