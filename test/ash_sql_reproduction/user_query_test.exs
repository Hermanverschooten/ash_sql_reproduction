defmodule AshSqlReproduction.UserQueryTest do
  use AshSqlReproduction.DataCase
  require Ash.Query
  alias AshSqlReproduction.{User, Domain}

  describe "User queries with StatusType" do
    # Skip by default since DB is not set up
    test "available_users query with NOT IN should convert atoms to integers" do
      # This test demonstrates the issue: atoms in NOT IN queries should be converted to integers
      # The query: status not in [:inactive, :suspended]
      # Should generate SQL: WHERE NOT (status = ANY([2, 4]))
      # But currently generates: WHERE NOT (status = ANY(["inactive", "suspended"]))

      assert_raise(
        Ash.Error.Unknown,
        ~r/Postgrex expected an integer.*got "inactive"/,
        fn ->
          User
          |> Ash.Query.for_read(:available_users)
          |> Ash.read!(domain: Domain)
        end
      )
    end

    # Skip by default since DB is not set up
    test "dynamic NOT IN query should convert atoms to integers" do
      # This test shows the same issue with dynamic filters
      excluded_statuses = [:inactive, :suspended]

      assert_raise(
        Ash.Error.Unknown,
        ~r/Postgrex expected an integer.*got "inactive"/,
        fn ->
          User
          |> Ash.Query.filter(status not in ^excluded_statuses)
          |> Ash.read!(domain: Domain)
        end
      )
    end

    test "demonstrates the type conversion issue" do
      # This test shows what SHOULD happen vs what DOES happen
      alias AshSqlReproduction.Types.StatusType

      # Test that our type correctly converts atoms to integers
      assert StatusType.dump_to_native(:inactive, nil) == {:ok, 2}
      assert StatusType.dump_to_native(:suspended, nil) == {:ok, 4}

      # The issue: when these atoms are used in NOT IN queries,
      # they should be converted to [2, 4] but instead become ["inactive", "suspended"]
      # This causes a type mismatch: bigint = ANY(text[])

      # Expected SQL parameters: [2, 4]
      # Actual SQL parameters: ["inactive", "suspended"]

      # This demonstrates the core issue that ash_sql should handle properly
      assert true, "This test documents the expected behavior for ash_sql to fix"
    end
  end
end
