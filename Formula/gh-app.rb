class GhApp < Formula
  desc "Repository-scoped GitHub App credential resolver for gh and HTTPS Git"
  homepage "https://github.com/ChronoAIProject/gh-app"
  url "https://github.com/ChronoAIProject/gh-app/archive/refs/tags/v0.1.1.tar.gz"
  sha256 "45e45474fef6d437d28df9c75fd113253118503a334b24f3b42dea852059b241"
  license "MIT"
  head "https://github.com/ChronoAIProject/gh-app.git", branch: "main"

  depends_on "go" => :build

  # GitHub source tarballs carry no .git, so `git describe` in the Makefile
  # would fall back to "dev". VERSION is passed explicitly so the installed
  # binary reports the release it came from.
  def install
    system "make", "VERSION=v#{version}", "build"
    bin.install "gh-app"
  end

  test do
    assert_equal "v#{version}", shell_output("#{bin}/gh-app version").strip
    assert_match "gh-app", shell_output("#{bin}/gh-app help")
  end
end
