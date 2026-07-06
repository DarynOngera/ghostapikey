defmodule GhostApiKeyNif.Application do
  @moduledoc false
  use Application

  @impl true
  def start(_type, _args) do
    {:ok, kek_hex} = Application.fetch_env(:ghost_api_key_nif, :kek_hex)
    {:ok, ciphertext_hex} = Application.fetch_env(:ghost_api_key_nif, :ciphertext_hex)
    {:ok, nonce_hex} = Application.fetch_env(:ghost_api_key_nif, :nonce_hex)
    {:ok, tag_hex} = Application.fetch_env(:ghost_api_key_nif, :tag_hex)
    require_mlock = Application.get_env(:ghost_api_key_nif, :require_mlock, true)

    :ok =
      GhostApiKeyNif.Native.init_vault(ciphertext_hex, nonce_hex, kek_hex, tag_hex, require_mlock)

    children = []
    opts = [strategy: :one_for_one, name: GhostApiKeyNif.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
