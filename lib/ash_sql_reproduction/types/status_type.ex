defmodule AshSqlReproduction.Types.StatusType do
  use Ash.Type

  @impl true
  def storage_type(_), do: :integer

  # Atom to integer mapping
  @status_to_int %{
    active: 1,
    inactive: 2,
    pending: 3,
    suspended: 4
  }

  @int_to_status Map.new(@status_to_int, fn {k, v} -> {v, k} end)

  @impl true
  def cast_input(value, _) when value in [:active, :inactive, :pending, :suspended],
    do: {:ok, value}

  def cast_input(value, _) when is_binary(value) do
    case value do
      "active" -> {:ok, :active}
      "inactive" -> {:ok, :inactive}
      "pending" -> {:ok, :pending}
      "suspended" -> {:ok, :suspended}
      _ -> :error
    end
  end

  def cast_input(value, _) when is_integer(value) do
    case Map.get(@int_to_status, value) do
      nil -> :error
      atom -> {:ok, atom}
    end
  end

  def cast_input(_, _), do: :error

  @impl true
  def cast_stored(value, _) when is_integer(value) do
    case Map.get(@int_to_status, value) do
      nil -> :error
      atom -> {:ok, atom}
    end
  end

  def cast_stored(_, _), do: :error

  @impl true
  def dump_to_native(value, _) when value in [:active, :inactive, :pending, :suspended] do
    case Map.get(@status_to_int, value) do
      nil -> :error
      int -> {:ok, int}
    end
  end

  def dump_to_native(_, _), do: :error

  def valid_statuses, do: [:active, :inactive, :pending, :suspended]
  def excluded_statuses, do: [:inactive, :suspended]
end
