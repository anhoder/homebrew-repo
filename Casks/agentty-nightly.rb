cask "agentty-nightly" do
  version :latest
  sha256 :no_check

  repo = "anhoder/agentty"
  release = JSON.parse(`curl -fsSL https://api.github.com/repos/#{repo}/releases/tags/nightly`)
  dmg = release.fetch("assets").find { |a| a["name"].end_with?(".dmg") }&.fetch("name")
  raise "No DMG asset found in the agentty nightly release" if dmg.nil?

  url "https://github.com/#{repo}/releases/download/nightly/#{dmg}"
  name "Agentty Nightly"
  desc "Nightly build of the agentty terminal emulator (kitty fork)"
  homepage "https://github.com/anhoder/agentty"

  depends_on macos: :monterey

  app "kitty.app"

  postflight_steps do
    # Nightly builds are unsigned and not notarized. Remove the quarantine
    # attribute so Gatekeeper does not block a Finder launch after install.
    on_macos do
      run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/kitty.app"]
    end
  end

  zap trash: [
    "~/.config/kitty",
    "~/Library/Preferences/net.kovidgoyal.kitty.plist",
    "~/Library/Saved Application State/net.kovidgoyal.kitty.savedState",
  ]

  caveats <<~EOS
    Agentty Nightly tracks the nightly build; upgrade with:
      brew upgrade --cask agentty-nightly
    The build is unsigned and not notarized, and the cask removes the
    quarantine attribute. It installs kitty.app and conflicts with the stable
    agentty cask.
  EOS
end
