# Formula do CLI nuvem.cash para o tap nuvemonline/tap. Fonte deste arquivo: o
# installer/homebrew/publish.sh preenche versão e sha256 de cada release e publica no tap
# (github.com/nuvemonline/homebrew-tap, Formula/nuvemcash.rb).
class Nuvemcash < Formula
  desc "CLI do nuvem.cash: gestão de custos de nuvem pelo terminal e por agentes de IA"
  homepage "https://nuvem.cash/"
  version "0.2.0"

  # Binários assinados (ECDSA) e, no macOS, notarizados; servidos pela api do produto.
  if OS.mac?
    url "https://api.nuvem.cash/cli/download/v#{version}/darwin/arm64"
    sha256 "ef09c8cea6ccc577d863eefb5ff8e8d5d6a13759e7e602260f42294d76146cf8"
  elsif Hardware::CPU.arm?
    url "https://api.nuvem.cash/cli/download/v#{version}/linux/arm64"
    sha256 "71ef739f33d1ece9617afbbd36cde2fe3447d469d95c92d3285c3584db708183"
  else
    url "https://api.nuvem.cash/cli/download/v#{version}/linux/amd64"
    sha256 "e5498a157f5c5758aa6bcef2a0e65fcb18b9e8c84015dc80229e63470b3491fe"
  end

  livecheck do
    url "https://api.nuvem.cash/cli/version"
    strategy :json do |json|
      json["version"]&.delete_prefix("v")
    end
  end

  def install
    # O download é o binário cru (sem arquivo compactado), sem o bit de execução.
    binary = Dir["nuvemcash-*"].first
    chmod 0755, binary
    bin.install binary => "nuvemcash"
    generate_completions_from_executable(bin/"nuvemcash", shell_parameter_format: :cobra,
                                                            shells:                 [:bash, :zsh, :fish])
  end

  def caveats
    <<~EOS
      Para atualizar, use `brew upgrade nuvemcash` (o `nuvemcash update` não troca uma instalação do Homebrew).
      Entre com `nuvemcash login` e, para agentes de IA, rode `nuvemcash skill install`.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nuvemcash --version")
  end
end
