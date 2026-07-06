defmodule GhostApiKeyPure do
  @moduledoc """
  POC for storing a shared API key using Pure Elixir approach.

  Uses Process.flag(:sensitive, true) + closure wrapping to keep the key
  out of Observer, :sys.get_state, dbg, and crash dumps.
  """
  def use_key(fun), do: GhostApiKeyPure.Vault.use_key(fun)
end
