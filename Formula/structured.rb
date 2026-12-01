class Structured < Formula
  desc "CLI for Structured, the daily planner"
  homepage "https://structured.app"
  version "1.0.0"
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
    url "https://github.com/unorderly/homebrew-tap/releases/download/structured-v1.0.0/structured-darwin-arm64"
    sha256 "f89794e68ac7ecdb0dc638d918de40406af06e0f44e5d39b66e6977d93bfe4a8"
  end

  on_linux do
    on_arm do
      url "https://github.com/unorderly/homebrew-tap/releases/download/structured-v1.0.0/structured-linux-arm64"
      sha256 "660c4c873825198357faae75a32a213bf18682c4ecc4da2eec0dc431e259dea4"
    end
    on_intel do
      url "https://github.com/unorderly/homebrew-tap/releases/download/structured-v1.0.0/structured-linux-x64"
      sha256 "e596552f146972247cc71dde7cf5acd3971b31e7b743754d5fcceb8053295870"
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
