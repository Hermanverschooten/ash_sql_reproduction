defmodule AshSqlReproduction.User do
  use Ash.Resource,
    domain: AshSqlReproduction.Domain,
    data_layer: AshPostgres.DataLayer

  postgres do
    table("users")
    repo(AshSqlReproduction.Repo)
  end

  attributes do
    uuid_primary_key(:id)
    attribute(:name, :string, allow_nil?: false)
    attribute(:email, :string, allow_nil?: false)
    attribute(:status, AshSqlReproduction.Types.StatusType, default: :active, allow_nil?: false)

    create_timestamp(:inserted_at)
    update_timestamp(:updated_at)
  end

  actions do
    defaults([:create, :read, :update, :destroy])

    read :active_users do
      filter(expr(status in [:active, :pending]))
    end

    # This query with NOT IN and atoms might trigger the ash_sql issue
    read :available_users do
      filter(expr(status not in [:inactive, :suspended]))
    end
  end
end
