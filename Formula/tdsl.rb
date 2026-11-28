class Tdsl < Formula
  desc "Timeline DSL compiler — text-based timelines with Wikidata import"
  homepage "https://github.com/keroway/timeline-dsl"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/keroway/timeline-dsl/releases/download/v3.0.1/tdsl-macos-aarch64.tar.gz"
      sha256 "1e461ae782c0bc0dd869556029d506516601ed249c7b74be3e087b862fcdf2ff"
    else
      url "https://github.com/keroway/timeline-dsl/releases/download/v3.0.1/tdsl-macos-x86_64.tar.gz"
      sha256 "ec23d36251f32db87cf09671dc7fa4f44a4fe4aacf81f12b0154d60262381226"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/keroway/timeline-dsl/releases/download/v3.0.1/tdsl-linux-aarch64.tar.gz"
      sha256 "b7970fe333e514f550f031fe6470df33f51e1dc94d3e02610b8788f1f2309520"
    else
      url "https://github.com/keroway/timeline-dsl/releases/download/v3.0.1/tdsl-linux-x86_64.tar.gz"
      sha256 "1760c712a99660b28e45c0a4bfcadd16d6de3ff1124c8af256c5fef7bec7704e"
    end
  end

  def install
    bin.install "tdsl"
    generate_completions_from_executable(bin/"tdsl", "completions")
  end

  def caveats
    <<~EOS
      Bash, zsh, and fish completions for `tdsl` were generated, but Homebrew
      does not auto-link completions from external taps by default. Run this
      once to enable them:
        brew completions link
    EOS
  end

  test do
    assert_match "tdsl", shell_output("#{bin}/tdsl --version")
    (testpath/"test.tdsl").write <<~EOS
      timeline "test" {
        unit year;
        range 1..100;
      }
      lane "main" as main { kind dynasty; order 1; }
      span main 10..50 "test span" {};
    EOS
    assert_match "lanes", shell_output("#{bin}/tdsl build #{testpath}/test.tdsl --pretty")

    system bin/"tdsl", "render", testpath/"test.tdsl", "-o", testpath/"out.html"
    assert_path_exists testpath/"out.html"
    assert_match "<svg", (testpath/"out.html").read

    assert_path_exists bash_completion/"tdsl"
    assert_path_exists zsh_completion/"_tdsl"
    assert_path_exists fish_completion/"tdsl.fish"
  end
end
