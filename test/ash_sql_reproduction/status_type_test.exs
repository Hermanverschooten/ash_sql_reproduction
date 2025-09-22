defmodule AshSqlReproduction.StatusTypeTest do
  use ExUnit.Case, async: true
  alias AshSqlReproduction.Types.StatusType

  describe "StatusType" do
    test "storage_type is integer" do
      assert StatusType.storage_type(nil) == :integer
    end

    test "cast_input accepts valid atoms" do
      assert StatusType.cast_input(:active, nil) == {:ok, :active}
      assert StatusType.cast_input(:inactive, nil) == {:ok, :inactive}
      assert StatusType.cast_input(:pending, nil) == {:ok, :pending}
      assert StatusType.cast_input(:suspended, nil) == {:ok, :suspended}
    end

    test "cast_input accepts valid strings" do
      assert StatusType.cast_input("active", nil) == {:ok, :active}
      assert StatusType.cast_input("inactive", nil) == {:ok, :inactive}
      assert StatusType.cast_input("pending", nil) == {:ok, :pending}
      assert StatusType.cast_input("suspended", nil) == {:ok, :suspended}
    end

    test "cast_input accepts valid integers" do
      assert StatusType.cast_input(1, nil) == {:ok, :active}
      assert StatusType.cast_input(2, nil) == {:ok, :inactive}
      assert StatusType.cast_input(3, nil) == {:ok, :pending}
      assert StatusType.cast_input(4, nil) == {:ok, :suspended}
    end

    test "cast_stored converts integers to atoms" do
      assert StatusType.cast_stored(1, nil) == {:ok, :active}
      assert StatusType.cast_stored(2, nil) == {:ok, :inactive}
      assert StatusType.cast_stored(3, nil) == {:ok, :pending}
      assert StatusType.cast_stored(4, nil) == {:ok, :suspended}
    end

    test "dump_to_native converts atoms to integers" do
      assert StatusType.dump_to_native(:active, nil) == {:ok, 1}
      assert StatusType.dump_to_native(:inactive, nil) == {:ok, 2}
      assert StatusType.dump_to_native(:pending, nil) == {:ok, 3}
      assert StatusType.dump_to_native(:suspended, nil) == {:ok, 4}
    end

    test "rejects invalid inputs" do
      assert StatusType.cast_input(:invalid, nil) == :error
      assert StatusType.cast_input("invalid", nil) == :error
      assert StatusType.cast_input(999, nil) == :error
      assert StatusType.cast_stored(999, nil) == :error
      assert StatusType.dump_to_native(:invalid, nil) == :error
    end
  end
end
