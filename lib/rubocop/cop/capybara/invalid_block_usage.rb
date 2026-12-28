# frozen_string_literal: true

module RuboCop
  module Cop
    module Capybara
      # Checks for missing or conflicting blocks in Capybara calls.
      #
      # @example
      #   # bad
      #   Capybara.using_session(:admin)
      #   window_opened_by
      #   switch_to_window(current_window) { page.title == 'Popup' }
      #   attach_file('Avatar', image_path) { click_button 'Upload' }
      #
      #   # good
      #   Capybara.using_session(:admin) { visit '/admin' }
      #   window_opened_by { click_link 'Open' }
      #   switch_to_window { page.title == 'Popup' }
      #   attach_file(image_path) { click_button 'Upload' }
      #
      class InvalidBlockUsage < RuboCop::Cop::Base
        MISSING = 'Call `%<method>s` with a block.'
        CONFLICT = 'Pass either a %<argument>s or a block to `%<method>s`, ' \
                   'not both.'
        RESTRICT_ON_SEND = %i[
          using_driver using_wait_time using_session
          window_opened_by switch_to_window attach_file
        ].freeze

        # @!method capybara_module?(node)
        def_node_matcher :capybara_module?, '(const {nil? cbase} :Capybara)'

        # @!method session_receiver?(node)
        def_node_matcher :session_receiver?, <<~PATTERN
          {nil? self (call {nil? self} :page)
           (call #capybara_module? :current_session)}
        PATTERN

        # @!method current_window?(node)
        def_node_matcher :current_window?, <<~PATTERN
          (send #session_receiver? :current_window)
        PATTERN

        def on_send(node)
          message = message_for(node)
          add_offense(node.loc.selector, message: message) if message
        end
        alias on_csend on_send

        private

        def message_for(node)
          case node.method_name
          when :using_driver, :using_session, :using_wait_time
            missing_block(node) if capybara_module?(node.receiver)
          when :window_opened_by
            missing_block(node) if session_receiver?(node.receiver)
          else
            conflicting_block(node) if session_receiver?(node.receiver)
          end
        end

        def missing_block(node)
          return if node.block_literal? || block_may_be_forwarded?(node)

          format(MISSING, method: node.method_name)
        end

        def block_may_be_forwarded?(node)
          last = node.last_argument
          last&.forwarded_args_type? ||
            (node.block_argument? && !last.children.first&.nil_type?)
        end

        def conflicting_block(node)
          return unless node.block_literal?

          args = node.arguments.reject { |arg| arg.hash_type? && !arg.braces? }
          return if args.any?(&:splat_type?)

          argument = conflicting_argument(node.method_name, args)
          return unless argument

          format(CONFLICT, method: node.method_name, argument: argument)
        end

        def conflicting_argument(method, args)
          # A dynamic first argument might be nil, which permits a block.
          case method
          when :switch_to_window
            'window' if args.one? && current_window?(args.first)
          when :attach_file
            'locator' if args.size == 2 && args.first.type?(:str, :dstr, :sym)
          end
        end
      end
    end
  end
end
