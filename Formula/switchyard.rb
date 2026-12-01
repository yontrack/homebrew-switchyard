class Switchyard < Formula
  desc "Kanban boards for Claude Code sessions"
  homepage "https://github.com/yontrack/switchyard"
  url "https://github.com/yontrack/switchyard/archive/refs/tags/0.2.2.tar.gz"
  sha256 "61b2e30fd3bfb61b93c8cb7bd8f4a68ebb9b2c712dd21f95b82926e2c760c34f"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/yontrack/switchyard"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "bcd46d821d685e8836b50122690603eaeb7ed9ee6d3cefc3a7775ebd8295824b"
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
