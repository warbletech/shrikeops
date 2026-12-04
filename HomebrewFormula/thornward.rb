class Thornward < Formula
  desc "Kubernetes security and compliance scanner CLI"
  homepage "https://github.com/warbletech/thornward"
  version "0.1.0"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/warbletech/thornward/releases/download/v#{version}/thornward-darwin-arm64"
      sha256 "" # TODO: Add SHA256 after first release
    else
      url "https://github.com/warbletech/thornward/releases/download/v#{version}/thornward-darwin-amd64"
      sha256 "" # TODO: Add SHA256 after first release
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/warbletech/thornward/releases/download/v#{version}/thornward-linux-arm64"
      sha256 "" # TODO: Add SHA256 after first release
    else
      url "https://github.com/warbletech/thornward/releases/download/v#{version}/thornward-linux-amd64"
      sha256 "" # TODO: Add SHA256 after first release
    end
  end

  def install
    bin.install Dir["thornward-*"].first => "thornward"
  end

  test do
    system "#{bin}/thornward", "--version"
  end
end
