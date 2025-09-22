defmodule AshSqlReproduction.UserActions do
  require Ash.Query
  alias AshSqlReproduction.{Domain, User}

  def create_user(name, email, status \\ :active) do
    User
    |> Ash.Changeset.for_create(:create, %{name: name, email: email, status: status})
    |> Ash.create!(domain: Domain)
  end

  def list_users do
    User
    |> Ash.Query.new()
    |> Ash.read!(domain: Domain)
  end

  def find_user_by_email(email) do
    User
    |> Ash.Query.filter(email == ^email)
    |> Ash.read_one!(domain: Domain)
  end

  # This might trigger ash_sql specific functionality
  def count_users do
    User
    |> Ash.Query.new()
    |> Ash.aggregate!(:count, field: :id, domain: Domain)
  end

  # This is the problematic query: NOT IN with atoms
  def get_available_users do
    User
    |> Ash.Query.for_read(:available_users)
    |> Ash.read!(domain: Domain)
  end

  # Alternative approach using dynamic filter
  def get_users_not_in_statuses(excluded_statuses) do
    User
    |> Ash.Query.filter(status not in ^excluded_statuses)
    |> Ash.read!(domain: Domain)
  end
end
