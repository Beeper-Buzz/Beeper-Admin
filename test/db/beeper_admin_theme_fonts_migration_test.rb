require 'test_helper'
require Rails.root.join('db', 'migrate', '20261128140100_beeper_admin_theme_fonts.rb').to_s

# Beeper's fonts reach a theme still on upstream's default font, and new installs, but never
# replace a font someone chose.
class BeeperAdminThemeFontsMigrationTest < ActiveSupport::TestCase
  setup do
    AdminTheme.delete_all
    Rails.cache.clear
  end

  teardown do
    AdminTheme.reset_column_information
    Rails.cache.clear
  end

  test 'new themes start with Michroma and Press Start 2P, and Reset goes back to them' do
    theme = AdminTheme.current
    assert_equal BeeperAdminThemeFonts::FONT, theme.font_family
    assert_equal BeeperAdminThemeFonts::ACCENT_FONT, theme.accent_font_family
    assert_equal BeeperAdminThemeFonts::FONT, AdminTheme.defaults[:font_family]
    assert_equal BeeperAdminThemeFonts::ACCENT_FONT, AdminTheme.defaults[:accent_font_family]
  end

  test 'a theme on the upstream default font with no accent font gets Beeper fonts' do
    theme = create_theme(font_family: BeeperAdminThemeFonts::UPSTREAM_FONT, accent_font_family: nil)
    migrate(:up)
    theme.reload
    assert_equal [BeeperAdminThemeFonts::FONT, BeeperAdminThemeFonts::ACCENT_FONT], [theme.font_family, theme.accent_font_family]
  end

  test 'a blank accent font counts as none' do
    theme = create_theme(font_family: BeeperAdminThemeFonts::UPSTREAM_FONT, accent_font_family: '')
    migrate(:up)
    assert_equal BeeperAdminThemeFonts::ACCENT_FONT, theme.reload.accent_font_family
  end

  test 'a font someone chose is kept' do
    chosen = create_theme(font_family: 'DM Sans, system-ui, sans-serif', accent_font_family: nil)
    migrate(:up)
    assert_equal ['DM Sans, system-ui, sans-serif', nil], [chosen.reload.font_family, chosen.accent_font_family]

    AdminTheme.delete_all
    accent_chosen = create_theme(font_family: BeeperAdminThemeFonts::UPSTREAM_FONT, accent_font_family: 'Orbitron, sans-serif')
    migrate(:up)
    assert_equal [BeeperAdminThemeFonts::UPSTREAM_FONT, 'Orbitron, sans-serif'],
                 [accent_chosen.reload.font_family, accent_chosen.accent_font_family]
  end

  test 'down puts back the upstream defaults and an unchanged theme' do
    theme = create_theme(font_family: BeeperAdminThemeFonts::FONT, accent_font_family: BeeperAdminThemeFonts::ACCENT_FONT)
    migrate(:down)
    AdminTheme.reset_column_information
    assert_equal BeeperAdminThemeFonts::UPSTREAM_FONT, AdminTheme.column_defaults['font_family']
    assert_nil AdminTheme.column_defaults['accent_font_family']
    assert_equal [BeeperAdminThemeFonts::UPSTREAM_FONT, nil], [theme.reload.font_family, theme.accent_font_family]
  ensure
    migrate(:up)
  end

  private

  def create_theme(**fonts)
    theme = AdminTheme.create!
    theme.update_columns(fonts)
    theme
  end

  def migrate(direction)
    ActiveRecord::Migration.suppress_messages { BeeperAdminThemeFonts.new.migrate(direction) }
  end
end
