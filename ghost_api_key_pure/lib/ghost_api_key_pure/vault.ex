defmodule GhostApiKeyPure.Vault do
  use GenServer

  @kek_fragment_hex Application.compile_env!(:ghost_api_key_pure, :kek_fragment_hex)
  @key_ciphertext_hex Application.compile_env!(:ghost_api_key_pure, :key_ciphertext_hex)
  @key_nonce_hex Application.compile_env!(:ghost_api_key_pure, :key_nonce_hex)
  @key_tag_hex Application.compile_env!(:ghost_api_key_pure, :key_tag_hex)

  @kek_fragment Base.decode16!(@kek_fragment_hex, case: :mixed)
  @ciphertext Base.decode16!(@key_ciphertext_hex, case: :mixed)
  @nonce Base.decode16!(@key_nonce_hex, case: :mixed)
  @tag Base.decode16!(@key_tag_hex, case: :mixed)

  def start_link(_) do
    GenServer.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  @doc """
  Runs `fun` with the plaintext API key. The key itself is never returned
  or logged — it is only passed as an argument to `fun`.

  WARNING: The protection provided by `:sensitive` and the closure only
  applies inside this Vault process. If `fun` hands the key off to another
  process, the protection does not follow it.

  DON'T do this:

      GhostApiKeyPure.use_key(fn key ->
        Task.async(fn ->
          make_api_call(key)  # key is now in the Task's heap
        end)
      end)

  DO this instead:

      GhostApiKeyPure.use_key(fn key ->
        make_api_call(key)  # stays inside the Vault process
      end)
  """
  def use_key(fun) when is_function(fun, 1) do
    GenServer.call(__MODULE__, {:use_key, fun})
  end

  @impl true
  def init(:ok) do
    Process.flag(:sensitive, true)

    kek =
      :crypto.hash(:sha256, @kek_fragment <> :crypto.hash(:sha256, Atom.to_string(__MODULE__)))

    plaintext =
      :crypto.crypto_one_time_aead(:aes_256_gcm, kek, @nonce, @ciphertext, "", @tag, false)

    {:ok, %{key_fun: fn -> plaintext end}}
  end

  @impl true
  def handle_call({:use_key, fun}, _from, %{key_fun: key_fun} = state) do
    {:reply, fun.(key_fun.()), state}
  end
end
