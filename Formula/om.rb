# typed: false
# frozen_string_literal: true

# Canonical Homebrew formula for `brew install om-hq/tap/om`.
#
# Tarball URLs below correspond to the canonical versioned aliases emitted by:
#   python3 onlymemes-distro/publish-r2-release.py \
#     --product om --version v0.9.1 --channel stable \
#     --artifacts-dir ./dist/om --bucket om-release
# from `onlymemes-distro/build-om.py --product-version 0.9.1` archives
# (`onlymemes-om-<target>-0.9.1-<rev12>.tar.gz` -> `om-0.9.1-<target>.tar.gz`).
#
# Before publishing this formula to the `om-hq/homebrew-tap` repository,
# replace each placeholder `sha256` below with the verified digest from:
#   https://release.om.network/om/v0.9.1/SHA256SUMS (signed by SHA256SUMS.asc)
class Om < Formula
  desc "Layer 2 Agent Control Plane (om, omd, om-desk, and bundled MCP runtime)"
  homepage "https://om.network"
  version "0.9.1"
  license "Proprietary"

  on_macos do
    depends_on arch: :arm64
    url "https://release.om.network/om/v0.9.1/om-0.9.1-darwin-arm64.tar.gz"
    sha256 "96ac641796d94c2985c3e56be754637835d378918a1b1ec66db084eafe8d5b3c"
  end

  on_linux do
    on_intel do
      url "https://release.om.network/om/v0.9.1/om-0.9.1-linux-x64.tar.gz"
      sha256 "60d23bd96b7101623d5c1ea99cff45ea311461d5a4898e89da62b462776db4a0"
    end

    on_arm do
      url "https://release.om.network/om/v0.9.1/om-0.9.1-linux-arm64.tar.gz"
      sha256 "f45e63b27860242fd8806f6c31fddcfaf25501a6e00e0e473747ea104a0bac40"
    end
  end

  def install
    # Keep the complete relocatable package prefix under libexec/ so `om` resolves
    # its bundled Bun runtime (lib/onlymemes/bun) and MCP server (share/onlymemes/mcp/server.js)
    # via realpath(bin/om) with zero external runtime dependencies.
    libexec.install Dir["*"]

    bin.install_symlink libexec/"bin/om"
    bin.install_symlink libexec/"bin/omd" if (libexec/"bin/omd").exist?
    bin.install_symlink libexec/"bin/om-desk" if (libexec/"bin/om-desk").exist?
    bin.install_symlink libexec/"bin/om-desktop" if (libexec/"bin/om-desktop").exist?
  end

  def caveats
    <<~EOS
      Daemon lifecycle is managed directly by `om` (never via Homebrew background daemons).

      First-run setup (creates local identity, starts the platform, and configures MCP clients):
        om init --mcp

      Start the local platform daemon manually:
        om platform start

      Check platform and MCP status:
        om platform status
        om mcp status
    EOS
  end

  test do
    assert_match "om ", shell_output("#{bin}/om --version")
    assert_match "wallet", shell_output("#{bin}/om --help")
    assert_match "full", shell_output("#{bin}/om --node-types")
  end
end
