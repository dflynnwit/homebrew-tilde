class Tilde < Formula
  desc "Text editor with an interface similar to many GUI text editors"
  homepage "https://github.com/dflynnwit/tilde"
  version "1.1.4"
  license "GPL-3.0-only"

  # Pre-built binary distribution — all libraries and data files are bundled.
  # No compilation required, so no extra Homebrew dependencies.
  #
  # IMPORTANT ARCHITECTURE NOTE:
  # tilde.real is built with @executable_path/libs/ for all its dylib references.
  # The entire package lives under libexec/tilde/ so the relative paths stay intact.
  # A thin wrapper script in bin/ sets the required environment variables.
  #
  on_arm do
    url "https://github.com/dflynnwit/tilde/releases/download/v1.1.4-macos-standalone-v4/tilde-v1.1.4-macos-standalone-v4-dirty-macos-arm64.tar.gz"
    sha256 "7a3798bf231a8d2acd1a0f12e4b01445954e9cff126ba91221d868977a987f71"
  end

  def install
    # Homebrew extracts the tarball and sets the CWD to the extracted
    # inner directory, so files are directly accessible here.
    libexec_dir = libexec/"tilde"
    libexec_dir.mkpath

    # Copy the entire package (binary, libs, data) into libexec/tilde/
    libexec_dir.install "tilde.real"
    libexec_dir.install "libs"
    libexec_dir.install "data"

    # Strip Gatekeeper quarantine so .ltc plugin bundles load without blocking
    system "xattr", "-dr", "com.apple.quarantine", libexec_dir.to_s rescue nil

    # Write a thin wrapper in bin/ using absolute paths.
    # NOTE: we cannot simply symlink the inner 'tilde' launcher because
    # the dirname-based path detection would break; absolute paths are reliable.
    (bin/"tilde").write <<~BASH
      #!/bin/bash
      TILDE_HOME="#{libexec}/tilde"
      xattr -dr com.apple.quarantine "$TILDE_HOME" 2>/dev/null
      export TILDE_DATADIR="$TILDE_HOME/data"
      export T3KEY_DATABASE_PATH="$TILDE_HOME/data/t3key"
      export TRANSCRIPT_PATH="$TILDE_HOME/data/transcript"
      export DYLD_LIBRARY_PATH="$TILDE_HOME/libs:$DYLD_LIBRARY_PATH"
      exec "$TILDE_HOME/tilde.real" "$@"
    BASH
    (bin/"tilde").chmod 0755
  end

  test do
    assert_match "Tilde", shell_output("#{bin}/tilde --version 2>&1")
  end
end
