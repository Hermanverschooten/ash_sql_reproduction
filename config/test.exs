import Config
config :ash, disable_async?: true

# Configure your database
#
# The MIX_TEST_PARTITION environment variable can be used
# to provide built-in test partitioning in CI environment.
# Run `mix help test` for more information.
config :ash_sql_reproduction, AshSqlReproduction.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "ash_sql_reproduction_test#{System.get_env("MIX_TEST_PARTITION")}",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: System.schedulers_online() * 2

# We don't run a server during test. If one is required,
# you can enable the server option below.
config :ash_sql_reproduction, AshSqlReproductionWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "tYKToLAQS7U2eR4fGjCz3tA73g1ghRL4YoMN4zP3sgvCH9eyJfAkXHQFyqn9GiXB",
  server: false

# Print only warnings and errors during test
config :logger, level: :warning

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime
