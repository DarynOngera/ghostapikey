defmodule GhostApiKeyPure.MixProject do
  use Mix.Project

  def project do
    [
      app: :ghost_api_key_pure,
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
      mod: {GhostApiKeyPure.Application, []}
    ]
  end

  defp deps, do: []
end
