class DevicebridgeAgent < Formula
  desc "Connects this machine to VectorOpus as a DeviceBridge device"
  homepage "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist"
  version "0.5.23"

  on_macos do
    on_arm do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.23/devicebridge-agent-darwin-arm64"
      sha256 "577ffbfd9b3f7d7376ff23f7d09b87945d226e2dc220126eeef5dd054b5ee5f3"
    end
    on_intel do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.23/devicebridge-agent-darwin-amd64"
      sha256 "032e71a40fe764dfd4128439860447e8334fddd2cd8e16087a740788d42b503b"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.23/devicebridge-agent-linux-arm64"
      sha256 "1dce7ab23e7115b30bdf4a23b1c409c494385de5a909ce42c2231f921793eb29"
    end
    on_intel do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.23/devicebridge-agent-linux-amd64"
      sha256 "a75a399e20595ae0e80204d3da2719408fb6851c5fda0d6b6263f1061c78cf2c"
    end
  end

  def install
    bin.install Dir["devicebridge-agent-*"].first => "devicebridge-agent"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/devicebridge-agent version")
  end
end
