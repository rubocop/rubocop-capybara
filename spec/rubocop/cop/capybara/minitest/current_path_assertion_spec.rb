# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Capybara::Minitest::CurrentPathAssertion do
  it 'registers an offense when using `assert_equal` with `current_path`' do
    expect_offense(<<~RUBY)
      assert_equal '/projects', current_path
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_current_path` instead of `assert_equal` with `current_path`.
      assert_equal('/projects', page.current_path)
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_current_path` instead of `assert_equal` with `current_path`.
    RUBY

    expect_correction(<<~RUBY)
      assert_current_path '/projects', ignore_query: true
      assert_current_path('/projects', ignore_query: true)
    RUBY
  end

  it 'registers an offense when the expected value is not a literal' do
    expect_offense(<<~RUBY)
      assert_equal projects_path, current_path
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_current_path` instead of `assert_equal` with `current_path`.
      assert_equal project_path(@project), current_path
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_current_path` instead of `assert_equal` with `current_path`.
    RUBY

    expect_correction(<<~RUBY)
      assert_current_path projects_path, ignore_query: true
      assert_current_path project_path(@project), ignore_query: true
    RUBY
  end

  it 'registers an offense when the arguments of `assert_equal` are reversed' do
    expect_offense(<<~RUBY)
      assert_equal current_path, '/projects'
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_current_path` instead of `assert_equal` with `current_path`.
      assert_equal(page.current_path, '/projects')
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_current_path` instead of `assert_equal` with `current_path`.
    RUBY

    expect_correction(<<~RUBY)
      assert_current_path '/projects', ignore_query: true
      assert_current_path('/projects', ignore_query: true)
    RUBY
  end

  it 'registers an offense when using `assert_match` with a regexp' do
    expect_offense(<<~RUBY)
      assert_match %r{/projects}, current_path
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_current_path` instead of `assert_match` with `current_path`.
      assert_match(/projects/i, page.current_path)
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_current_path` instead of `assert_match` with `current_path`.
    RUBY

    expect_correction(<<~RUBY)
      assert_current_path %r{/projects}, ignore_query: true
      assert_current_path(/projects/i, ignore_query: true)
    RUBY
  end

  it 'keeps a trailing comma when correcting a multiline assertion' do
    expect_offense(<<~RUBY)
      assert_equal(
      ^^^^^^^^^^^^^ Use `assert_current_path` instead of `assert_equal` with `current_path`.
        '/projects',
        current_path,
      )
    RUBY

    expect_correction(<<~RUBY)
      assert_current_path(
        '/projects', ignore_query: true,
      )
    RUBY
  end

  it 'does not autocorrect `assert_match` without a regexp literal' do
    expect_offense(<<~RUBY)
      assert_match '/projects', current_path
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_current_path` instead of `assert_match` with `current_path`.
      assert_match pattern, current_path
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_current_path` instead of `assert_match` with `current_path`.
    RUBY

    expect_no_corrections
  end

  it 'does not autocorrect an assertion with a message' do
    expect_offense(<<~RUBY)
      assert_equal '/projects', current_path, 'wrong page'
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_current_path` instead of `assert_equal` with `current_path`.
      assert_match %r{/projects}, current_path, 'wrong page'
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `assert_current_path` instead of `assert_match` with `current_path`.
    RUBY

    expect_no_corrections
  end

  it 'does not register an offense when using `assert_current_path`' do
    expect_no_offenses(<<~RUBY)
      assert_current_path '/projects', ignore_query: true
      assert_current_path %r{/projects}
    RUBY
  end

  it 'does not register an offense for `current_path` of other receivers' do
    expect_no_offenses(<<~RUBY)
      assert_equal '/projects', request.current_path
      assert_equal '/projects', @page.current_path
    RUBY
  end

  it 'does not register an offense when `current_path` is not asserted on' do
    expect_no_offenses(<<~RUBY)
      assert_equal '/projects', current_path.chomp('/')
      assert_equal '/projects', path
      assert_match current_path, '/projects/1'
      refute_equal '/projects', current_path
    RUBY
  end
end
