class Aip < Formula
  desc "Switch Claude Code, Codex and Gemini CLIs between accounts, locally or across a tailnet"
  homepage "https://github.com/NikaGeospatial/homebrew-aip"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/NikaGeospatial/homebrew-aip/releases/download/v0.1.0/aip_darwin_arm64"
      sha256 "d2133a6b3bfba28838fb944804abb9f4f01fc4ed2f1e9b9815f2cf6dc4842555"
    end
    on_intel do
      url "https://github.com/NikaGeospatial/homebrew-aip/releases/download/v0.1.0/aip_darwin_amd64"
      sha256 "f86b493960f678755f3f2f8b75bf48224f56d6571ca09b16b077b08bbc897f26"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/NikaGeospatial/homebrew-aip/releases/download/v0.1.0/aip_linux_arm64"
      sha256 "2bdf6bdf025bd6ecf8a2879b4c8a5587b8fa649c22cb36de725264d98637f4ab"
    end
    on_intel do
      url "https://github.com/NikaGeospatial/homebrew-aip/releases/download/v0.1.0/aip_linux_amd64"
      sha256 "c0d5cc1fea5a2c6630d1a65a79a94ed73c4f75301c2e7065c165b9a8293af83f"
    end
  end

  def install
    bin.install Dir["aip_*"].first => "aip"
  end

  def caveats
    <<~EOS
      aip switches between several logins of Claude Code, Codex and Gemini CLI.
      Your existing logins keep working as the "default" profiles. Try:

        aip ls                           # profiles and the account each uses
        aip login claude@personal        # sign in to a second account
        aip claude@personal              # run Claude Code as that account
        aip use claude@personal          # make it the default for `aip claude`
        aip usage                        # remaining 5-hour / weekly limits
        aip @mini claude@work            # same, on another Mac over SSH (Tailscale)
        aip doctor                       # diagnose problems

      Using T3 Code: add one Claude instance per account, with
      CLAUDE_CONFIG_DIR = $(aip path claude@personal). Full guide:
        https://github.com/NikaGeospatial/homebrew-aip#use-it-with-t3-code
    EOS
  end

  test do
    assert_match "aip v#{version}", shell_output("#{bin}/aip version")
    assert_match "switch AI coding CLIs", shell_output("#{bin}/aip help")
  end
end
