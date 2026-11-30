class Switchyard < Formula
  desc "Kanban boards for Claude Code sessions"
  homepage "https://github.com/yontrack/switchyard"
  url "https://github.com/yontrack/switchyard/archive/refs/tags/0.2.1.tar.gz"
  sha256 "3d5e9ee8006ed6ce32beb40ff9ecd651d9ce42f40c5f138ddb17caea6c0405be"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/yontrack/switchyard"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "14ed614be69bf55f8c89d134ad33baa6195377e14bce51eb358cbb13d588b9f7"
  end

  depends_on arch: :arm64
  depends_on macos: :sequoia

  # The bottle holds a prebuilt, signed Switchyard.app. Cleaning would strip its executables and
  # break the signature.
  skip_clean "Switchyard.app"

  def install
    # The release workflow builds and signs the app and bottles it from an archive of the app.
    # There is no source build: without a bottle, this formula cannot install.
    odie "Switchyard ships as a bottle (Apple silicon, macOS 15 or later)." unless File.directory?("Switchyard.app")

    prefix.install "Switchyard.app"
    (bin/"switchyard").write <<~SH
      #!/bin/bash
      # Launcher for Switchyard.app, which sits next to bin in the keg.
      here="$(cd "$(dirname "$(/usr/bin/readlink -f "$0")")" && pwd)"
      app="$here/../Switchyard.app"
      case "${1:-}" in
        --version|-V)
          echo "switchyard #{version}"
          ;;
        --foreground)
          # Run in this terminal, with its environment (for example SWITCHYARD_DATA_DIR).
          shift
          exec "$app/Contents/MacOS/switchyard" "$@"
          ;;
        "")
          exec /usr/bin/open "$app"
          ;;
        *)
          echo "usage: switchyard [--version | --foreground]" >&2
          exit 2
          ;;
      esac
    SH
    chmod 0755, bin/"switchyard"
  end

  def caveats
    <<~EOS
      Switchyard.app is installed in the Cellar. Start it with:
        switchyard
      To see it in Finder, link it into /Applications:
        ln -sf "#{opt_prefix}/Switchyard.app" /Applications/Switchyard.app
      The app is signed ad hoc, not notarized. Homebrew does not quarantine it.
      It needs the Claude Code CLI (claude) installed and logged in.
    EOS
  end

  test do
    assert_match "switchyard #{version}", shell_output("#{bin}/switchyard --version")
    assert_path_exists prefix/"Switchyard.app/Contents/MacOS/switchyard"
    assert_path_exists prefix/"Switchyard.app/Contents/MacOS/switchyard-relay"
  end
end
