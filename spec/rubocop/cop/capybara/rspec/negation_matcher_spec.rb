# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Capybara::RSpec::NegationMatcher do
  let(:cop_config) { { 'EnforcedStyle' => enforced_style } }

  shared_examples 'double negation' do
    %i[selector css xpath text title current_path link button
       field checked_field unchecked_field select table
       sibling ancestor content element].each do |matcher|
      it 'registers an offense when using ' \
         "`expect(...).not_to have_no_#{matcher}`" do
        expect_offense(<<~RUBY, matcher: matcher)
          expect(page).not_to have_no_#{matcher}('a')
                       ^^^^^^^^^^^^^^^^{matcher} Use `expect(...).to have_#{matcher}`.
        RUBY

        expect_correction(<<~RUBY)
          expect(page).to have_#{matcher}('a')
        RUBY
      end
    end

    it 'registers an offense when using ' \
       '`expect(...).to_not have_no_matcher`' do
      expect_offense(<<~RUBY)
        expect(page).to_not have_no_link 'Home'
                     ^^^^^^^^^^^^^^^^^^^ Use `expect(...).to have_link`.
        expect(page).to_not have_no_css('.item', text: 'a', count: 2)
                     ^^^^^^^^^^^^^^^^^^ Use `expect(...).to have_css`.
      RUBY

      expect_correction(<<~RUBY)
        expect(page).to have_link 'Home'
        expect(page).to have_css('.item', text: 'a', count: 2)
      RUBY
    end

    it 'keeps a block when correcting a double negation' do
      expect_offense(<<~RUBY)
        expect(page).not_to have_no_css('.item') do |el|
                     ^^^^^^^^^^^^^^^^^^ Use `expect(...).to have_css`.
          el.visible?
        end
      RUBY

      expect_correction(<<~RUBY)
        expect(page).to have_css('.item') do |el|
          el.visible?
        end
      RUBY
    end

    it 'does not register an offense when using ' \
       '`expect(...).not_to have_no_css` without argument' do
      expect_no_offenses(<<~RUBY)
        expect(page).not_to have_no_css
      RUBY
    end
  end

  context 'with EnforcedStyle `have_no`' do
    let(:enforced_style) { 'have_no' }

    it_behaves_like 'double negation'

    %i[selector css xpath text title current_path link button
       field checked_field unchecked_field select table
       sibling ancestor content element].each do |matcher|
      it 'registers an offense when using ' \
         "`expect(...).not_to have_#{matcher}`" do
        expect_offense(<<~RUBY, matcher: matcher)
          expect(page).not_to have_#{matcher}('a')
                       ^^^^^^^^^^^^^{matcher} Use `expect(...).to have_no_#{matcher}`.
        RUBY

        expect_correction(<<~RUBY)
          expect(page).to have_no_#{matcher}('a')
        RUBY
      end

      it 'does not register an offense when using ' \
         "`expect(...).not_to have_#{matcher}` without argument" do
        expect_no_offenses(<<~RUBY)
          expect(page).not_to have_#{matcher}
        RUBY
      end

      it 'does not register an offense when using ' \
         "`expect(...).to have_no_#{matcher}`" do
        expect_no_offenses(<<~RUBY)
          expect(page).to have_no_#{matcher} 'a'
        RUBY
      end
    end

    it 'registers an offense when using ' \
       '`expect(...).to_not have_matcher`' do
      expect_offense(<<~RUBY)
        expect(page).to_not have_selector 'a'
                     ^^^^^^^^^^^^^^^^^^^^ Use `expect(...).to have_no_selector`.
        expect(page).to_not have_css('a')
                     ^^^^^^^^^^^^^^^ Use `expect(...).to have_no_css`.
      RUBY

      expect_correction(<<~RUBY)
        expect(page).to have_no_selector 'a'
        expect(page).to have_no_css('a')
      RUBY
    end

    it 'registers an offense when using ' \
       '`expect(...).not_to have_text` with heredoc' do
      expect_offense(<<~RUBY)
        expect(page).not_to have_text(exact_text: <<~TEXT)
                     ^^^^^^^^^^^^^^^^ Use `expect(...).to have_no_text`.
          foo
        TEXT
      RUBY

      expect_correction(<<~RUBY)
        expect(page).to have_no_text(exact_text: <<~TEXT)
          foo
        TEXT
      RUBY
    end
  end

  context 'with EnforcedStyle `not_to`' do
    let(:enforced_style) { 'not_to' }

    it_behaves_like 'double negation'

    %i[selector css xpath text title current_path link button
       field checked_field unchecked_field select table
       sibling ancestor content element].each do |matcher|
      it 'registers an offense when using ' \
         "`expect(...).to have_no_#{matcher}`" do
        expect_offense(<<~RUBY, matcher: matcher)
          expect(page).to have_no_#{matcher}('a')
                       ^^^^^^^^^^^^{matcher} Use `expect(...).not_to have_#{matcher}`.
        RUBY

        expect_correction(<<~RUBY)
          expect(page).not_to have_#{matcher}('a')
        RUBY
      end

      it 'does not register an offense when using ' \
         "`expect(...).not_to have_#{matcher}`" do
        expect_no_offenses(<<~RUBY)
          expect(page).not_to have_#{matcher} 'a'
        RUBY
      end

      it 'registers an offense when using ' \
         '`expect(...).to have_no_text` with heredoc' do
        expect_offense(<<~RUBY)
          expect(page).to have_no_text(exact_text: <<~TEXT)
                       ^^^^^^^^^^^^^^^ Use `expect(...).not_to have_text`.
            foo
          TEXT
        RUBY

        expect_correction(<<~RUBY)
          expect(page).not_to have_text(exact_text: <<~TEXT)
            foo
          TEXT
        RUBY
      end
    end
  end
end
