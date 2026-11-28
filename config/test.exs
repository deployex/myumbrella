import Config

config :app_1, App1.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "myumbrella_test#{System.get_env("MIX_TEST_PARTITION")}",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: System.schedulers_online() * 2

# Don't actually run or schedule jobs during tests; assert on them instead.
config :app_1, Oban, testing: :manual

# We don't run a server during test. If one is required,
# you can enable the server option below.
config :app_web, AppWebWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "f19KRnZZqZXD8AKBN4sR+00UbOwno8CB6ibf3dHjIuuGN3Kc8ZG+ftSuMLbQmTF0",
  server: false

# Print only warnings and errors during test
config :logger, level: :warning

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime

# Enable helpful, but potentially expensive runtime checks
config :phoenix_live_view,
  enable_expensive_runtime_checks: true
