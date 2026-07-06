defmodule KeyVaultNif.MixProject do
  use Mix.Project

  def project do
    [
      app: :key_vault_nif,
      version: "0.1.0",
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      rustler_crates: rustler_crates()
    ]
  end

  def application do
    [
      extra_applications: [:crypto],
      mod: {KeyVaultNif.Application, []}
    ]
  end

  defp deps do
    [
      {:rustler, "~> 0.34"}
    ]
  end

  defp rustler_crates do
    [
      vault_nif: [
        path: "native/vault_nif",
        mode: if(Mix.env() == :prod, do: :release, else: :debug)
      ]
    ]
  end
end
