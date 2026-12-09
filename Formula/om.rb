# typed: false
# frozen_string_literal: true

# Canonical Homebrew formula for `brew install om-hq/tap/om`.
#
# Tarball URLs below correspond to the canonical versioned aliases emitted by:
#   python3 onlymemes-distro/publish-r2-release.py \
#     --product om --version v0.9.4 --channel stable \
#     --artifacts-dir ./dist/om --bucket om-release
# from `onlymemes-distro/build-om.py --product-version 0.9.4` archives
# (`onlymemes-om-<target>-0.9.4-<rev12>.tar.gz` -> `om-0.9.4-<target>.tar.gz`).
#
# Before publishing this formula to the `om-hq/homebrew-tap` repository,
# replace each placeholder `sha256` below with the verified digest from:
#   https://release.om.network/om/v0.9.4/SHA256SUMS (signed by SHA256SUMS.asc)
class Om < Formula
  desc "Layer 2 Agent Control Plane (om, omd, om-desk, and bundled MCP runtime)"
  homepage "https://om.network"
  version "0.9.4"
  license "Proprietary"

  on_macos do
    depends_on arch: :arm64
    url "https://release.om.network/om/v0.9.4/om-0.9.4-darwin-arm64.tar.gz"
    sha256 "06ac1cc18976836f0945e9279191dfb6cae8e85ab54568b6be0959b25b3d4fe9"
  end

  on_linux do
    on_intel do
      url "https://release.om.network/om/v0.9.4/om-0.9.4-linux-x64.tar.gz"
      sha256 "a425f00e4f40e86033a03bd78afedef4c9f428957da2b067c682e955781c02cc"
    end

    on_arm do
      url "https://release.om.network/om/v0.9.4/om-0.9.4-linux-arm64.tar.gz"
      sha256 "8083d2ec429255ee28a7d03d0d9896716f880f45677734fe3f5fce543ff5e1de"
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
