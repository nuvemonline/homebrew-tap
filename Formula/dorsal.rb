# Formula do CLI do Dorsal para o tap nuvemonline/tap. Fonte deste arquivo: o
# installer/homebrew/publish.sh preenche versão e sha256 de cada release e publica no tap
# (github.com/nuvemonline/homebrew-tap, Formula/dorsal.rb).
class Dorsal < Formula
  desc "CLI do Dorsal: administração comercial da Nuvem.Online por agentes de IA"
  homepage "https://dorsal.nuvem.online/"
  version "0.1.0"

  # Binários assinados (ECDSA) e, no macOS, notarizados; servidos pela api do produto.
  if OS.mac?
    url "https://dorsal-api.nuvem.online/cli/download/v#{version}/darwin/arm64"
    sha256 "2f28b52c4e6263811bf2657f78ba345eb0b7c012e36652c3caf60b1a21b4cba5"
  elsif Hardware::CPU.arm?
    url "https://dorsal-api.nuvem.online/cli/download/v#{version}/linux/arm64"
    sha256 "85556141080496d86406200506ef94a00c320bb29272e5dd8181df7027242c4d"
  else
    url "https://dorsal-api.nuvem.online/cli/download/v#{version}/linux/amd64"
    sha256 "1eecf6a1a31016522f16c96e5ccdbe11565d5e1231f4cd5a42f3ad9776fafe88"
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
