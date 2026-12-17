class Aip < Formula
  desc "Switch Claude Code, Codex and Gemini CLI accounts, locally or over a tailnet"
  homepage "https://github.com/NikaGeospatial/homebrew-aip"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/NikaGeospatial/homebrew-aip/releases/download/v0.1.1/aip_darwin_arm64"
      sha256 "078138659eb262143da943b3a1a4d23d459ff4ab6038f0dab9e28af32106e133"
    end
    on_intel do
      url "https://github.com/NikaGeospatial/homebrew-aip/releases/download/v0.1.1/aip_darwin_amd64"
      sha256 "d0aaa0fc434abe8b3c13307961b1c02acaabc451f0e2d729b3c973743f3743ca"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/NikaGeospatial/homebrew-aip/releases/download/v0.1.1/aip_linux_arm64"
      sha256 "4018d9de4ce6a9a88adddd3c44efadb4f66ad8232aa2db8f47717fb7206e1b36"
    end
    on_intel do
      url "https://github.com/NikaGeospatial/homebrew-aip/releases/download/v0.1.1/aip_linux_amd64"
      sha256 "20d907b292df7bf677b2b6ec8831ac65b55299d87e41c53a802b9e7d21a8a743"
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
