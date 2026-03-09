class Tilde < Formula
  desc "Text editor with an interface similar to many GUI text editors"
  homepage "https://github.com/dflynnwit/tilde"
  version "1.1.4"
  license "GPL-3.0-only"

  # Pre-built binary distribution — all libraries and data files are bundled.
  # No compilation required, so no build-time dependencies.
  #
  # IMPORTANT ARCHITECTURE NOTE:
  # tilde.real is built with @executable_path/libs/ for all its dylib references.
  # The entire package must live together under libexec/tilde/ so that the
  # relative paths stay intact. We then symlink the launcher into bin/.
  #
  on_arm do
    url "https://github.com/dflynnwit/tilde/releases/download/v1.1.4-macos-standalone-v4/tilde-v1.1.4-macos-standalone-v4-dirty-macos-arm64.tar.gz"
    sha256 "7a3798bf231a8d2acd1a0f12e4b01445954e9cff126ba91221d868977a987f71"
  end

  # No Homebrew dependencies needed: all dylibs (libtranscript, libt3widget,
  # libunistring, pcre2, etc.) are bundled in libs/ and data files in data/.

  def install
    # Find the package directory inside the tarball
    pkg_dir = Dir["tilde-*"].first
    raise "Could not find package directory in tarball" unless pkg_dir

    # Install everything under libexec/tilde/ to preserve the relative layout:
    #   libexec/tilde/tilde.real   <-- the binary (uses @executable_path/libs/)
    #   libexec/tilde/libs/        <-- bundled dylibs
    #   libexec/tilde/data/        <-- base.config, transcript/*.ltc, t3key/*
    (libexec/"tilde").install Dir["#{pkg_dir}/*"]

    # Strip quarantine from all bundled files so macOS Gatekeeper does not
    # block dynamic loading of .ltc plugin bundles.
    system "xattr", "-dr", "com.apple.quarantine", "#{libexec}/tilde" rescue nil

    # Write a thin wrapper in bin/ that sets env vars using absolute paths
    # and delegates to the real launcher inside libexec.
    # We write our own rather than symlinking, because the libexec launcher
    # uses dirname-based path detection which would resolve to libexec on symlink.
    (bin/"tilde").write <<~BASH
      #!/bin/bash
      TILDE_HOME="#{libexec}/tilde"
      # Ensure quarantine is cleared (in case it was re-applied)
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
    # Smoke test: --version should exit cleanly
    assert_match "Tilde", shell_output("#{bin}/tilde --version 2>&1")
  end
end
