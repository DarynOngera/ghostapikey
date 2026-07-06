defmodule KeyVaultPure.MixProject do
  use Mix.Project

  def project do
    [
      app: :key_vault_pure,
      version: "0.1.0",
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:crypto],
      mod: {KeyVaultPure.Application, []}
    ]
  end

  defp deps, do: []
end
