class DevicebridgeAgent < Formula
  desc "Connects this machine to VectorOpus as a DeviceBridge device"
  homepage "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist"
  version "0.5.22"

  on_macos do
    on_arm do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.22/devicebridge-agent-darwin-arm64"
      sha256 "a1fc81d81850f1ae9ede0a5986456b1b56ef979dff2c76c50de5b53295fcb63a"
    end
    on_intel do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.22/devicebridge-agent-darwin-amd64"
      sha256 "414deb396d9410a93a37ead572562947f2b2ee32733e56df10fe66a12e5aa5f8"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.22/devicebridge-agent-linux-arm64"
      sha256 "fc1d482bd543db50d8342137ebdb4f91a777f174e4e27d3fdcf5cd7e02f03454"
    end
    on_intel do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.22/devicebridge-agent-linux-amd64"
      sha256 "d4360e6b00e70ead2ef4848d2d6c300fab4af3e2d950f4f707b1b26ea32424bf"
    end
  end

  def install
    bin.install Dir["devicebridge-agent-*"].first => "devicebridge-agent"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/devicebridge-agent version")
  end
end
