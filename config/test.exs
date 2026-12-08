import Config

config :elixir_todo_list, ElixirTodoList.Repo,
  database: Path.expand("../elixir_todo_list_test.db", __DIR__),
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: 1

config :elixir_todo_list, ElixirTodoListWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "DH3OXQMmXj30nwQkNei9+DhLyxeLtadn19nd5J9qggEozV4ceUWjpGcmHv4+GVAM",
  server: false

config :elixir_todo_list, ElixirTodoList.Mailer, adapter: Swoosh.Adapters.Test

config :swoosh, :api_client, false

config :logger, level: :warning

config :phoenix, :plug_init_mode, :runtime

config :phoenix_live_view,
  enable_expensive_runtime_checks: true
