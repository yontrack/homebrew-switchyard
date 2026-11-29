class Switchyard < Formula
  desc "Kanban boards for AI coding sessions (delivery-spike placeholder)"
  homepage "https://github.com/yontrack/switchyard"
  url "https://github.com/yontrack/switchyard/archive/7173b7ac33f3d80046a6f24ea5fe9e96d797344b.tar.gz"
  version "0.0.0.1"
  sha256 "36ea4f7bacdddef96d8d0f79d3a7ad7a1511ff9b096f6b4a4fd20ff714bed240"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/yontrack/switchyard"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "79eb219006f6f0991576c797bc0cbbccf4595fda45ccb262e885f6ebde9faa6f"
    sha256 cellar: :any_skip_relocation, sequoia:       "b12ab909a83d752147185206e3095b719ad4dae16bb52cbd7fae93302dab60a7"
  end

  depends_on :macos

  # Bottles carry an ad hoc or Developer ID signature. Cleaning would strip
  # the executable and invalidate that signature.
  skip_clean "Switchyard.app"

  def install
    system "packaging/placeholder/build.sh", version.to_s, buildpath/"out"
    prefix.install "out/Switchyard.app"
    bin.write_exec_script prefix/"Switchyard.app/Contents/MacOS/switchyard"
  end

  def caveats
    <<~EOS
      Switchyard.app is installed in the Cellar. To launch it:
        open "#{opt_prefix}/Switchyard.app"
      To see it in /Applications:
        ln -sf "#{opt_prefix}/Switchyard.app" /Applications/Switchyard.app
    EOS
  end

  test do
    assert_match "switchyard-placeholder #{version}", shell_output("#{bin}/switchyard --version")
  end
end
