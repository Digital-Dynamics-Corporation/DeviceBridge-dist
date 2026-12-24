class DevicebridgeAgent < Formula
  desc "Connects this machine to VectorOpus as a DeviceBridge device"
  homepage "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist"
  version "0.5.21"

  on_macos do
    on_arm do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.21/devicebridge-agent-darwin-arm64"
      sha256 "47ddd1666158627e7e5742f557797e48db6b0506512ad6097d096a5eda84acdb"
    end
    on_intel do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.21/devicebridge-agent-darwin-amd64"
      sha256 "7080b43387ce9df505c3c464c38afd765f0616c8fda242a5699e30a2fea776fc"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.21/devicebridge-agent-linux-arm64"
      sha256 "2f7252e8b2ab49a004b50fa410f4a32f5c416a540667dc3898174e0c1390b893"
    end
    on_intel do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.21/devicebridge-agent-linux-amd64"
      sha256 "60432d40ead8a594be4babd337ab3b2304fc46b8dc0cd4dbba817ace616796fe"
    end
  end

  def install
    bin.install Dir["devicebridge-agent-*"].first => "devicebridge-agent"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/devicebridge-agent version")
  end
end
