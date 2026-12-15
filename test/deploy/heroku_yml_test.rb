require "test_helper"

# Migrations have to finish before the new code serves traffic: user saves read the profile tables.
class HerokuYmlTest < ActiveSupport::TestCase
  setup do
    @config = YAML.safe_load(Rails.root.join("heroku.yml").read)
  end

  test "a release phase runs db:migrate from the web image" do
    assert_equal "web", @config.dig("release", "image")
    assert_equal ["bundle exec rails db:migrate"], @config.dig("release", "command")
  end

  # The trunk precompiles at boot; this fork precompiles in the image build instead (Dockerfile),
  # so a booting dyno never runs it (it pushed a 512 MB dyno into R14s and H12s).
  test "the web process only serves: assets are precompiled in the image, not at boot" do
    refute_includes @config.dig("run", "web"), "assets:precompile"
    assert_includes @config.dig("run", "web"), "rails server"
    assert_equal "Dockerfile", @config.dig("build", "docker", "web")
  end
end
