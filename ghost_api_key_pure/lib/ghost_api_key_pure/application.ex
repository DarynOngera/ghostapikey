defmodule GhostApiKeyPure.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      GhostApiKeyPure.Vault
    ]

    opts = [strategy: :one_for_one, name: GhostApiKeyPure.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
