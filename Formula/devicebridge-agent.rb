class DevicebridgeAgent < Formula
  desc "Connects this machine to VectorOpus as a DeviceBridge device"
  homepage "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist"
  version "0.5.19"

  on_macos do
    on_arm do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.19/devicebridge-agent-darwin-arm64"
      sha256 "3f30a003da37fee04c31d07c012553a0a8a6d241f7d936bfe2b8723527272a7f"
    end
    on_intel do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.19/devicebridge-agent-darwin-amd64"
      sha256 "cf67b8d1579feeede5c6355b0060cde5bc922f7e8c32d3c8637d68553860e28a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.19/devicebridge-agent-linux-arm64"
      sha256 "065b8ad51aa2fa0dda5c5effdc5e45b447ecbd81750863e0a75f41bfd2d1c549"
    end
    on_intel do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.19/devicebridge-agent-linux-amd64"
      sha256 "a29c20036b54cc978c42eb010ec549d67060d7caba865eac4d127491ee5e3114"
    end
  end

  def install
    bin.install Dir["devicebridge-agent-*"].first => "devicebridge-agent"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/devicebridge-agent version")
  end
end
