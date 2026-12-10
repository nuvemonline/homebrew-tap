# Formula do CLI nuvem.insure para o tap nuvemonline/tap. Fonte deste arquivo: o
# installer/homebrew/publish.sh preenche versão e sha256 de cada release e publica no tap
# (github.com/nuvemonline/homebrew-tap, Formula/nuveminsure.rb).
class Nuveminsure < Formula
  desc "CLI do nuvem.insure: backup centralizado pelo terminal e por agentes de IA"
  homepage "https://nuvem.insure/"
  version "0.7.1"

  # Binários assinados (ECDSA) e, no macOS, notarizados; servidos pela api do produto.
  if OS.mac?
    url "https://api.nuvem.insure/cli/download/v#{version}/darwin/arm64"
    sha256 "e01c531a3977b62d0e564a29ca977084c998b7005b9e9de4c7b31982a9bbe775"
  elsif Hardware::CPU.arm?
    url "https://api.nuvem.insure/cli/download/v#{version}/linux/arm64"
    sha256 "fc766a1453a6fab26873f03942292578b27ec2116207124029366a8a0ebf2852"
  else
    url "https://api.nuvem.insure/cli/download/v#{version}/linux/amd64"
    sha256 "9526335c18bf8a98ec49c29c73fe1921a358d903224e52535dbd425864836f64"
  end

  livecheck do
    url "https://api.nuvem.insure/cli/version"
    strategy :json do |json|
      json["version"]&.delete_prefix("v")
    end
  end

  def install
    # O download é o binário cru (sem arquivo compactado), sem o bit de execução.
    binary = Dir["nuveminsure-*"].first
    chmod 0755, binary
    bin.install binary => "nuveminsure"
    generate_completions_from_executable(bin/"nuveminsure", shell_parameter_format: :cobra,
                                                            shells:                 [:bash, :zsh, :fish])
  end

  def caveats
    <<~EOS
      Para atualizar, use `brew upgrade nuveminsure` (o `nuveminsure update` não troca uma instalação do Homebrew).
      Entre com `nuveminsure login` e, para agentes de IA, rode `nuveminsure skill install`.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nuveminsure --version")
  end
end
