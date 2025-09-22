# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :spark, formatter: ["Ash.Resource": [section_order: [:postgres]]]

config :ash_sql_reproduction,
  ecto_repos: [AshSqlReproduction.Repo],
  generators: [timestamp_type: :utc_datetime],
  ash_domains: [AshSqlReproduction.Domain]

# Configures the endpoint
config :ash_sql_reproduction, AshSqlReproductionWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [json: AshSqlReproductionWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: AshSqlReproduction.PubSub,
  live_view: [signing_salt: "WU1ZWVDv"]

# Configures Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
