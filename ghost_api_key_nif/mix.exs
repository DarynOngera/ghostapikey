defmodule GhostApiKeyNif.MixProject do
  use Mix.Project

  def project do
    [
      app: :ghost_api_key_nif,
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
      mod: {GhostApiKeyNif.Application, []}
    ]
  end

  defp deps do
    [
      {:rustler, "~> 0.34"}
    ]
  end

  defp rustler_crates do
    [
      ghost_api_key_nif: [
        path: "native/ghost_api_key_nif",
        mode: if(Mix.env() == :prod, do: :release, else: :debug)
      ]
    ]
  end
end
