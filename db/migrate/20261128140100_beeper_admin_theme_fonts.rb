# Beeper's admin fonts: Michroma for the text and Press Start 2P as the accent font (badges,
# counts, labels and small headings). New installs get them as column defaults, which is also
# what Configuration > Theme's Reset to Defaults goes back to (AdminTheme.defaults). The theme
# row already saved changes only while it still has upstream's default font and no accent font,
# so a font someone chose is kept.
class BeeperAdminThemeFonts < ActiveRecord::Migration[6.1]
  UPSTREAM_FONT = 'Inter, system-ui, sans-serif'.freeze
  FONT = 'Michroma, sans-serif'.freeze
  ACCENT_FONT = 'Press Start 2P, monospace'.freeze

  class Theme < ActiveRecord::Base
    self.table_name = 'admin_themes'
  end

  def up
    change_column_default :admin_themes, :font_family, from: UPSTREAM_FONT, to: FONT
    change_column_default :admin_themes, :accent_font_family, from: nil, to: ACCENT_FONT
    Theme.reset_column_information
    Theme.where(font_family: UPSTREAM_FONT, accent_font_family: [nil, ''])
         .update_all(font_family: FONT, accent_font_family: ACCENT_FONT, updated_at: Time.current)
    Rails.cache.delete('admin_theme/current')
  end

  def down
    change_column_default :admin_themes, :font_family, from: FONT, to: UPSTREAM_FONT
    change_column_default :admin_themes, :accent_font_family, from: ACCENT_FONT, to: nil
    Theme.reset_column_information
    Theme.where(font_family: FONT, accent_font_family: ACCENT_FONT)
         .update_all(font_family: UPSTREAM_FONT, accent_font_family: nil, updated_at: Time.current)
    Rails.cache.delete('admin_theme/current')
  end
end
