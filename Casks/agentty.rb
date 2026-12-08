cask "agentty" do
  version "0.51.0.4"
  sha256 "d8862e466b238e75b72ca03e956359053752dfd0a151f5afa7a12548cf45c257"

  url "https://github.com/anhoder/agentty/releases/download/v0.51.0-agentty.4/kitty-#{version}.dmg"
  name "Agentty"
  desc "GPU-based terminal emulator (agentty fork of kitty)"
  homepage "https://github.com/anhoder/agentty"

  livecheck do
    url "https://api.github.com/repos/anhoder/agentty/releases/latest"
    strategy :json do |json|
      json["tag_name"]&.sub(/^v/, "")&.sub("-agentty.", ".")
    end
  end

  depends_on macos: :monterey

  app "kitty.app"

  postflight_steps do
    # The fork's DMGs are unsigned and not notarized. Remove the quarantine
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
    Agentty is unsigned and not notarized. The cask removes the quarantine
    attribute so the app launches without a Gatekeeper prompt.
    It installs kitty.app and conflicts with the official kitty cask.
  EOS
end
