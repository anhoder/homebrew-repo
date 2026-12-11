cask "agentty-nightly" do
  version :latest
  sha256 :no_check

  # The stable asset name is reused by every nightly build. The sha256 query
  # parameter is updated by CI to bust Homebrew's download cache, so an
  # upgrade always fetches the current nightly instead of a cached DMG.
  url "https://github.com/anhoder/agentty/releases/download/nightly/kitty-nightly.dmg?sha256=448301b33638e61a23c426a9abe19781128fa58cc0e844378603e1cc85866ba3"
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
    Agentty Nightly tracks the nightly build. Run:
      brew update && brew upgrade --cask agentty-nightly
    or force a fresh download with:
      brew reinstall --cask agentty-nightly
    The build is unsigned and not notarized, and the cask removes the
    quarantine attribute. It installs kitty.app and conflicts with the stable
    agentty cask.
  EOS
end
