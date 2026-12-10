# typed: false
# frozen_string_literal: true

# Canonical Homebrew formula for `brew install om-hq/tap/om`.
#
# Tarball URLs below correspond to the canonical versioned aliases emitted by:
#   python3 onlymemes-distro/publish-r2-release.py \
#     --product om --version v0.9.13 --channel stable \
#     --artifacts-dir ./dist/om --bucket om-release
# from `onlymemes-distro/build-om.py --product-version 0.9.13` archives
# (`onlymemes-om-<target>-0.9.13-<rev12>.tar.gz` -> `om-0.9.13-<target>.tar.gz`).
#
# Before publishing this formula to the `om-hq/homebrew-tap` repository,
# replace each placeholder `sha256` below with the verified digest from:
#   https://release.om.network/om/v0.9.13/SHA256SUMS (signed by SHA256SUMS.asc)
class Om < Formula
  desc "Layer 2 Agent Control Plane (om, omd, om-desk, and bundled MCP runtime)"
  homepage "https://om.network"
  version "0.9.13"
  license "Proprietary"

  on_macos do
    depends_on arch: :arm64
    url "https://release.om.network/om/v0.9.13/om-0.9.13-darwin-arm64.tar.gz"
    sha256 "8e01890537ee7ab341f5159b8777ddd3f68b83b269501022032d8f59d1962c19"
  end

  on_linux do
    on_intel do
      url "https://release.om.network/om/v0.9.13/om-0.9.13-linux-x64.tar.gz"
      sha256 "c20371cac68a802019d9bcfb719cb0de16bf4ec5e417edb1445eb3b67150c352"
    end

    on_arm do
      url "https://release.om.network/om/v0.9.13/om-0.9.13-linux-arm64.tar.gz"
      sha256 "785ef8f2094ec8df787ab644ce8f1bc4d9b84209d94cc23cb15fc01f10666168"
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
