defmodule AshSqlReproduction.Repo do
  use AshPostgres.Repo,
    otp_app: :ash_sql_reproduction

  @impl true
  def installed_extensions do
    ["uuid-ossp", "citext", "ash-functions"]
  end

  @impl true
  def min_pg_version do
    %Version{major: 14, minor: 0, patch: 0}
  end

  # Don't open unnecessary transactions
  # will default to `false` in 4.0
  @impl true
  def prefer_transaction? do
    false
  end
end
