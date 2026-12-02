cask "display-steward" do
  version "1.1.1"
  sha256 "8d77acb7f07103e686ac100adb03fafc599a642eb9f3aff01014680234d05d5e"

  url "https://github.com/anhoder/display-steward/releases/download/v#{version}/Display-Steward-#{version}.dmg"
  name "Display Steward"
  desc "Menu bar app for rule-driven display management"
  homepage "https://github.com/anhoder/display-steward"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :ventura

  app "Display Steward.app"

  # Mirror the project's install.sh: register the LaunchAgent so the app
  # starts at login and stays alive, with logs under ~/Library/Logs.
  postflight_steps do
    mkdir_p "Library/LaunchAgents", base: :home
    mkdir_p "Library/Logs", base: :home

    # Homebrew applies the quarantine attribute to every cask download (no DSL
    # opt-out in this version), which would make Gatekeeper block manual
    # launches of the ad-hoc-signed app. Strip it so Finder launches work.
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Display Steward.app"]

    # v1.1.1 release artifacts lost the executable bit in the GitHub Actions
    # artifact round-trip (actions/upload-artifact does not preserve Unix
    # modes); the CI fix lands in the next release. Restore it so the
    # LaunchAgent can exec the app. No-op once the artifact is fixed.
    set_permissions "Display Steward.app/Contents/MacOS/DisplaySteward", "0755",
                    base: :appdir, recursive: false

    # launchd refuses to bootstrap a LaunchAgent from a sandboxed process, so
    # render the plist and run the launchctl calls from the unsandboxed parent.
    # `:if_needed` selects that execution path without prompting for sudo.
    run "/bin/sh", args: ["-c", <<~SH], sudo: :if_needed
      label=com.anhoder.display-steward
      uid=$(id -u)
      plist="$HOME/Library/LaunchAgents/$label.plist"
      /bin/launchctl bootout "gui/$uid/$label" 2>/dev/null || true
      cat > "$plist" <<PLIST
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE plist PUBLIC "-//Apple Computer//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
      <plist version="1.0">
      <dict>
          <key>Label</key>
          <string>$label</string>
          <key>ProgramArguments</key>
          <array>
              <string>{{appdir}}/Display Steward.app/Contents/MacOS/DisplaySteward</string>
          </array>
          <key>RunAtLoad</key>
          <true/>
          <key>KeepAlive</key>
          <dict>
              <key>SuccessfulExit</key>
              <false/>
          </dict>
          <key>LimitLoadToSessionType</key>
          <string>Aqua</string>
          <key>ProcessType</key>
          <string>Interactive</string>
          <key>StandardOutPath</key>
          <string>$HOME/Library/Logs/$label.log</string>
          <key>StandardErrorPath</key>
          <string>$HOME/Library/Logs/$label.error.log</string>
      </dict>
      </plist>
      PLIST
      /bin/launchctl bootstrap "gui/$uid" "$plist" ||
        echo "Warning: could not start $label now; it will start at next login." >&2
    SH
  end

  uninstall launchctl: "com.anhoder.display-steward",
            signal:    ["TERM", "DisplaySteward"]

  zap trash: [
    "~/.config/display-steward",
    "~/Library/Application Support/Display Steward",
    "~/Library/LaunchAgents/com.anhoder.display-steward.plist",
    "~/Library/Logs/com.anhoder.display-steward.error.log",
    "~/Library/Logs/com.anhoder.display-steward.log",
    "~/Library/Preferences/com.anhoder.display-steward.plist",
    "~/Library/Saved Application State/com.anhoder.display-steward.savedState",
  ]

  caveats <<~EOS
    Display Steward is ad-hoc signed and not notarized. The cask removes the
    quarantine attribute on install, so the app launches without a Gatekeeper
    prompt; System Settings may still list it under "unidentified developer".
  EOS
end
