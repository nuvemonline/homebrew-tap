# Formula do CLI do Dorsal para o tap nuvemonline/tap. Fonte deste arquivo: o
# installer/homebrew/publish.sh preenche versão e sha256 de cada release e publica no tap
# (github.com/nuvemonline/homebrew-tap, Formula/dorsal.rb).
class Dorsal < Formula
  desc "CLI do Dorsal: administração comercial da Nuvem.Online por agentes de IA"
  homepage "https://dorsal.nuvem.online/"
  version "0.2.0"

  # Binários assinados (ECDSA) e, no macOS, notarizados; servidos pela api do produto.
  if OS.mac?
    url "https://dorsal-api.nuvem.online/cli/download/v#{version}/darwin/arm64"
    sha256 "f418e96e53a8177a9a9b81d7c69a0ddcda6a7795eb5c865347a07a786ea187d5"
  elsif Hardware::CPU.arm?
    url "https://dorsal-api.nuvem.online/cli/download/v#{version}/linux/arm64"
    sha256 "9f6cc089e40d2a8fbbcadffcfec97891fd92b85db54ca760912f92aa976a42f7"
  else
    url "https://dorsal-api.nuvem.online/cli/download/v#{version}/linux/amd64"
    sha256 "9265541a0ca433ef79882555569733eef770d85add30d9eb8285b57e80a90543"
  end

  livecheck do
    url "https://dorsal-api.nuvem.online/cli/version"
    strategy :json do |json|
      json["version"]&.delete_prefix("v")
    end
  end

  def install
    # O download é o binário cru (sem arquivo compactado), sem o bit de execução.
    binary = Dir["dorsal-*"].first
    chmod 0755, binary
    bin.install binary => "dorsal"
    generate_completions_from_executable(bin/"dorsal", shell_parameter_format: :cobra,
                                                            shells:                 [:bash, :zsh, :fish])
  end

  def caveats
    <<~EOS
      Para atualizar, use `brew upgrade dorsal` (o `dorsal update` não troca uma instalação do Homebrew).
      Entre com `dorsal login` e, para agentes de IA, rode `dorsal skill install`.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dorsal --version")
  end
end
