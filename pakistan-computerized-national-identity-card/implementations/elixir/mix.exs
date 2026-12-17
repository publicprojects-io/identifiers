defmodule PublicProjects.PakistanComputerizedNationalIdentityCard.MixProject do
  use Mix.Project

  @version "0.1.1"
  @source_url "https://github.com/publicprojects-io/pakistan-computerized-national-identity-card"
  @package_url "https://github.com/publicprojects-io/pakistan-computerized-national-identity-card/tree/main/implementations/elixir"

  def project do
    [
      app: :pakistan_computerized_national_identity_card,
      version: @version,
      elixir: "~> 1.15",
      start_permanent: Mix.env() == :prod,
      deps: [],
      name: "pakistan-computerized-national-identity-card-with-elixir",
      description:
        "Validate the Computerized National Identity Card Number (CNIC) of Pakistan: format, embedded date and check digit where published.",
      source_url: @source_url,
      homepage_url: @package_url,
      package: package(),
      docs: docs()
    ]
  end

  def application do
    [extra_applications: []]
  end

  defp package do
    [
      licenses: [
        "MIT",
        "Apache-2.0",
        "BSD-3-Clause",
        "GPL-2.0-only",
        "GPL-3.0-only",
        "OGL-UK-3.0",
        "CC-BY-SA-4.0"
      ],
      maintainers: ["Joel Parker Henderson"],
      links: %{"GitHub" => @package_url},
      files: ~w(lib spec mix.exs .formatter.exs README.md LICENSE.md LICENSES)
    ]
  end

  defp docs do
    [
      main: "readme",
      extras: ["README.md", "spec/index.md", "LICENSE.md"],
      source_url: @source_url,
      source_url_pattern:
        "#{@source_url}/blob/implementations/elixir/v#{@version}/implementations/elixir/%{path}#L%{line}"
    ]
  end
end
