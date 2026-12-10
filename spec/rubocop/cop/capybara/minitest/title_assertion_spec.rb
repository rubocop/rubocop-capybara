# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Capybara::Minitest::TitleAssertion do
  it 'registers an offense when using `assert_equal` with `page.title`' do
    expect_offense(<<~RUBY)
      assert_equal 'Dashboard', page.title
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_title` instead of `assert_equal` with `page.title`.
      assert_equal('Dashboard', page.title)
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_title` instead of `assert_equal` with `page.title`.
      assert_equal expected_title, self.page.title
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_title` instead of `assert_equal` with `page.title`.
      assert_equal 'Dashboard', page&.title
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_title` instead of `assert_equal` with `page.title`.
    RUBY

    expect_correction(<<~RUBY)
      assert_title 'Dashboard', exact: true
      assert_title('Dashboard', exact: true)
      assert_title expected_title, exact: true
      assert_title 'Dashboard', exact: true
    RUBY
  end

  it 'registers an offense when using `assert_includes` with `page.title`' do
    expect_offense(<<~RUBY)
      assert_includes page.title, 'Dashboard'
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_title` instead of `assert_includes` with `page.title`.
      assert_includes(page.title, 'Dashboard')
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_title` instead of `assert_includes` with `page.title`.
    RUBY

    expect_correction(<<~RUBY)
      assert_title 'Dashboard'
      assert_title('Dashboard')
    RUBY
  end

  it 'registers an offense when using `assert_match` with `page.title`' do
    expect_offense(<<~RUBY)
      assert_match /Dashboard/, page.title
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_title` instead of `assert_match` with `page.title`.
      assert_match(/Dash.*board/i, page.title)
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_title` instead of `assert_match` with `page.title`.
      assert_match 'Dashboard', page.title
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_title` instead of `assert_match` with `page.title`.
    RUBY

    expect_correction(<<~RUBY)
      assert_title /Dashboard/
      assert_title(/Dash.*board/i)
      assert_title 'Dashboard'
    RUBY
  end

  it 'registers an offense without autocorrection when a message is given' do
    expect_offense(<<~RUBY)
      assert_equal 'Dashboard', page.title, 'wrong title'
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_title` instead of `assert_equal` with `page.title`.
      assert_includes page.title, 'Dashboard', 'wrong title'
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_title` instead of `assert_includes` with `page.title`.
      assert_match /Dashboard/, page.title, 'wrong title'
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_title` instead of `assert_match` with `page.title`.
    RUBY

    expect_no_corrections
  end

  it 'does not register an offense when using `assert_title`' do
    expect_no_offenses(<<~RUBY)
      assert_title 'Dashboard', exact: true
      assert_title 'Dashboard'
      assert_title /Dashboard/
    RUBY
  end

  it 'does not register an offense for titles not taken from `page`' do
    expect_no_offenses(<<~RUBY)
      assert_equal 'Dashboard', title
      assert_equal 'Dashboard', post.title
      assert_includes post.title, 'Dashboard'
      assert_match /Dashboard/, post.title
    RUBY
  end

  it 'does not register an offense when `page.title` is not the actual value' do
    expect_no_offenses(<<~RUBY)
      assert_includes titles, page.title
      assert_match page.title, 'Dashboard'
      assert_equal 'Dashboard', page.title.strip
    RUBY
  end

  it 'does not register an offense for other assertions' do
    expect_no_offenses(<<~RUBY)
      refute_equal 'Dashboard', page.title
      assert page.title
    RUBY
  end
end
