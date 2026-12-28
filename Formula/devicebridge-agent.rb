class DevicebridgeAgent < Formula
  desc "Connects this machine to VectorOpus as a DeviceBridge device"
  homepage "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist"
  version "0.5.24"

  on_macos do
    on_arm do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.24/devicebridge-agent-darwin-arm64"
      sha256 "81f6241084d251407864b38ed0fedb799e2fbcb8d84567b4134049740e32e376"
    end
    on_intel do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.24/devicebridge-agent-darwin-amd64"
      sha256 "1034914c489d579cbb1ddc836819067c189a1655f444e1a44cabc4f153cc6507"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.24/devicebridge-agent-linux-arm64"
      sha256 "1f695f4e65d2a48665f141057c72d9f96abedddc6746cd0ad305cbf4acbff6e2"
    end
    on_intel do
      url "https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/download/v0.5.24/devicebridge-agent-linux-amd64"
      sha256 "784458b0af9b77780656d2055d24d050d2bf9e290c95f2b8fd80f8894ec2620a"
    end
  end

  def install
    bin.install Dir["devicebridge-agent-*"].first => "devicebridge-agent"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/devicebridge-agent version")
  end
end
