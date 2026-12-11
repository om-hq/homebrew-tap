# typed: false
# frozen_string_literal: true

# Canonical Homebrew formula for `brew install om-hq/tap/om`.
#
# Tarball URLs below correspond to the canonical versioned aliases emitted by:
#   python3 onlymemes-distro/publish-r2-release.py \
#     --product om --version v0.9.16 --channel stable \
#     --artifacts-dir ./dist/om --bucket om-release
# from `onlymemes-distro/build-om.py --product-version 0.9.16` archives
# (`onlymemes-om-<target>-0.9.16-<rev12>.tar.gz` -> `om-0.9.16-<target>.tar.gz`).
#
# Before publishing this formula to the `om-hq/homebrew-tap` repository,
# replace each placeholder `sha256` below with the verified digest from:
#   https://release.om.network/om/v0.9.16/SHA256SUMS (signed by SHA256SUMS.asc)
class Om < Formula
  desc "Layer 2 Agent Control Plane (om, omd, om-desk, and bundled MCP runtime)"
  homepage "https://om.network"
  version "0.9.16"
  license "Proprietary"

  on_macos do
    depends_on arch: :arm64
    url "https://release.om.network/om/v0.9.16/om-0.9.16-darwin-arm64.tar.gz"
    sha256 "14edae86267fdedb99de416d7dd0676a9a929e79e616d01b38b8a06a48beaac9"
  end

  on_linux do
    on_intel do
      url "https://release.om.network/om/v0.9.16/om-0.9.16-linux-x64.tar.gz"
      sha256 "64819da7e8cb01e0b64dd07a450b88231a854acdfb2875dd59763b2b1ccb32be"
    end

    on_arm do
      url "https://release.om.network/om/v0.9.16/om-0.9.16-linux-arm64.tar.gz"
      sha256 "fa4ecc44042562488c7b181aa8fc2524e9c7ca5afa587e3f853061a13f856f86"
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
    bin.install_symlink libexec/"bin/ominf-daemon" if (libexec/"bin/ominf-daemon").exist?
    bin.install_symlink libexec/"bin/ominf-cli" if (libexec/"bin/ominf-cli").exist?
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
