class DevicebridgeAgent < Formula
  desc "Connects this machine to VectorOpus as a DeviceBridge device"
  homepage "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist"
  version "0.5.20"

  on_macos do
    on_arm do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.20/devicebridge-agent-darwin-arm64"
      sha256 "c5796c0300f710b298d8f3c2c6f0909fa2b0ee47d9147dbd62ee035385df6648"
    end
    on_intel do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.20/devicebridge-agent-darwin-amd64"
      sha256 "12e28c38a05b5d9c6d6016e23cc5bf72ae913d6c4ec4163ae77019c1463c6009"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.20/devicebridge-agent-linux-arm64"
      sha256 "8b34ff4a381506392b4145f971e6a44f3339886626b8059c79b969509ae284ae"
    end
    on_intel do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.20/devicebridge-agent-linux-amd64"
      sha256 "55ee767a44cbdb40b0f13d4708243c04712c1dc05693b2dbb0746f8468271d5a"
    end
  end

  def install
    bin.install Dir["devicebridge-agent-*"].first => "devicebridge-agent"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/devicebridge-agent version")
  end
end
