class Structured < Formula
  desc "CLI for Structured, the daily planner"
  homepage "https://structured.app"
  version "1.1.0"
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
    url "https://github.com/unorderly/homebrew-tap/releases/download/structured-v1.1.0/structured-darwin-arm64"
    sha256 "f936f035b73d4e5b80b8aa6b0d5050c97ba907970c382ada6bf834aece6ed5ae"
  end

  on_linux do
    on_arm do
      url "https://github.com/unorderly/homebrew-tap/releases/download/structured-v1.1.0/structured-linux-arm64"
      sha256 "5dd306969cf8034aa5a8855eb4d254aba3fde4cae6149e205e10b76dc14248dd"
    end
    on_intel do
      url "https://github.com/unorderly/homebrew-tap/releases/download/structured-v1.1.0/structured-linux-x64"
      sha256 "b45c6cb5b8b9ac841682ef9bf7ddffef02473352607ed15fe9bee6896ee5aea6"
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
