defmodule KeyVaultNif.Application do
  @moduledoc false
  use Application

  @impl true
  def start(_type, _args) do
    {:ok, kek_hex} = Application.fetch_env(:key_vault_nif, :kek_hex)
    {:ok, ciphertext_hex} = Application.fetch_env(:key_vault_nif, :ciphertext_hex)
    {:ok, nonce_hex} = Application.fetch_env(:key_vault_nif, :nonce_hex)
    {:ok, tag_hex} = Application.fetch_env(:key_vault_nif, :tag_hex)

    :ok = KeyVaultNif.Native.init_vault(ciphertext_hex, nonce_hex, kek_hex, tag_hex)

    children = []
    opts = [strategy: :one_for_one, name: KeyVaultNif.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
