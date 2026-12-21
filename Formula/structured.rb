class Structured < Formula
  desc "CLI for Structured, the daily planner"
  homepage "https://structured.app"
  version "1.2.0"
  license :cannot_represent

  # Building from source needs SSH access to the private repository.
  head do
    url "ssh://git@github.com/unorderly/structured-cli.git", branch: "main"
    depends_on "go" => :build
  end

  # Prebuilt binaries are published to this tap's own releases, so installing
  # does not require access to the private structured-cli source repository.
  on_macos do
    depends_on macos: :sequoia
    depends_on arch: :arm64
    url "https://github.com/unorderly/homebrew-tap/releases/download/structured-v1.2.0/structured-darwin-arm64"
    sha256 "abdf909bc1ed773ed998cb1d0d509cc707b02396758ffe2706488d0176e8bf62"
  end

  on_linux do
    on_arm do
      url "https://github.com/unorderly/homebrew-tap/releases/download/structured-v1.2.0/structured-linux-arm64"
      sha256 "2d606d5c1ea5f1c3c1fb77eec159c7043358b59c842a520d9ea34d3c775fee4a"
    end
    on_intel do
      url "https://github.com/unorderly/homebrew-tap/releases/download/structured-v1.2.0/structured-linux-x64"
      sha256 "5cb583120e3907d74cdb9a459ec622aae29a137bd9c43307d20e79ce04093d9d"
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
