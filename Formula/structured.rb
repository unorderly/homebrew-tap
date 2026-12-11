class Structured < Formula
  desc "CLI for Structured, the daily planner"
  homepage "https://structured.app"
  version "1.0.1"
  license :cannot_represent

  # Building from source needs SSH access to the private repository.
  head do
    url "ssh://git@github.com/unorderly/structured-cli.git", branch: "main"
    depends_on "go" => :build
  end

  # Prebuilt binaries are published to this tap's own releases, so installing
  # does not require access to the private structured-cli source repository.
  on_macos do
    depends_on macos: :sonoma
    depends_on arch: :arm64
    url "https://github.com/unorderly/homebrew-tap/releases/download/structured-v1.0.1/structured-darwin-arm64"
    sha256 "1b8dc32a42b7f98ca40ef67cdeebce6787211cb6a9afcced3672458a87d75bd7"
  end

  on_linux do
    on_arm do
      url "https://github.com/unorderly/homebrew-tap/releases/download/structured-v1.0.1/structured-linux-arm64"
      sha256 "ecb913df4b59948fd5ededd5da88670c71f15c824c4c25540bb6218e1926c272"
    end
    on_intel do
      url "https://github.com/unorderly/homebrew-tap/releases/download/structured-v1.0.1/structured-linux-x64"
      sha256 "d746711828403ecd1a70f0a3054853da71d5fd6eca0d7e9561cb01d81a5ece60"
    end
  end

  def install
    if build.head?
      ENV["CGO_ENABLED"] = "0"
      ldflags = "-s -w -X github.com/unorderly/structured-cli/internal/cli.version=#{version}"
      system "go", "build", "-trimpath", "-ldflags=#{ldflags}", "-o", bin/"structured", "./cmd/structured"
    else
      bin.install Dir["structured-*"].first => "structured"
    end

    bin.install_symlink bin/"structured" => "strct"
  end

  test do
    assert_match "structured version", shell_output("#{bin}/structured --version")
    assert_match "structured version", shell_output("#{bin}/strct --version")
  end
end
