# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Capybara::InvalidBlockUsage do
  it 'requires blocks on Capybara configuration helpers' do
    expect_offense(<<~RUBY)
      Capybara.using_driver(:selenium)
               ^^^^^^^^^^^^ Call `using_driver` with a block.
      ::Capybara.using_session(:admin)
                 ^^^^^^^^^^^^^ Call `using_session` with a block.
      Capybara.using_wait_time(5, &nil)
               ^^^^^^^^^^^^^^^ Call `using_wait_time` with a block.
    RUBY
  end

  it 'requires a block passed to window_opened_by itself' do
    expect_offense(<<~RUBY)
      tap { window_opened_by }
            ^^^^^^^^^^^^^^^^ Call `window_opened_by` with a block.
      page&.window_opened_by(wait: 4)
            ^^^^^^^^^^^^^^^^ Call `window_opened_by` with a block.
    RUBY
  end

  it 'reports a definite window or upload locator alongside a literal block' do
    expect_offense(<<~RUBY)
      switch_to_window(current_window) { true }
      ^^^^^^^^^^^^^^^^ Pass either a window or a block to `switch_to_window`, not both.
      page.attach_file('Avatar', image_path, make_visible: true) { upload }
           ^^^^^^^^^^^ Pass either a locator or a block to `attach_file`, not both.
    RUBY
  end

  it 'accepts valid block forms, including forwarded or numbered blocks' do
    expect_no_offenses(<<~RUBY)
      Capybara.using_driver(:selenium) { visit '/' }
      Capybara.using_wait_time(2, &action)
      Capybara.using_session(:admin) { _1.visit '/' }
      page.window_opened_by(&open_window)
      def wrapper(...)
        Capybara.current_session.window_opened_by(...)
      end
      page.switch_to_window(wait: 2) { true }
      switch_to_window(current_window)
      attach_file(image_path, make_visible: true) { upload }
    RUBY
  end

  it 'does not guess a dynamic locator, splat, or block argument' do
    expect_no_offenses(<<~RUBY)
      attach_file(nil, path) { upload }
      attach_file(locator, path) { upload }
      attach_file(*args) { upload }
      attach_file('Avatar', path, &optional_action)
      switch_to_window(maybe_window) { true }
      switch_to_window(nil) { true }
    RUBY
  end

  it 'ignores unrelated receivers with the same method names' do
    expect_no_offenses(<<~RUBY)
      Other::Capybara.using_driver(:browser)
      browser.window_opened_by
      browser.switch_to_window(current_window) { true }
      uploader.attach_file('Avatar', path) { upload }
    RUBY
  end
end
