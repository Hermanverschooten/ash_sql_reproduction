# Ash SQL Upgrade Issue Reproduction

This project reproduces an issue with ash_sql upgrades when using custom Ash.Type with "NOT IN" queries containing lists of atoms.

## Issue Description

The problem occurs when:
1. Using a custom Ash.Type (like StatusType)
2. Performing "NOT IN" queries with lists of atoms
3. Upgrading ash_sql versions

## Setup

This is a minimal Phoenix application with Ash Framework dependencies:

- `ash ~> 3.5`
- `ash_postgres ~> 2.6`
- `ash_sql ~> 0.2.90`

## Project Structure

- `lib/ash_sql_reproduction/types/status_type.ex` - Custom Ash.Type for user status (atom→integer mapping)
- `lib/ash_sql_reproduction/user.ex` - User resource with status attribute and problematic queries
- `lib/ash_sql_reproduction/domain.ex` - Ash domain configuration
- `lib/ash_sql_reproduction/repo.ex` - AshPostgres repo
- `lib/ash_sql_reproduction/user_actions.ex` - Actions that trigger the issue
- `test/ash_sql_reproduction/status_type_test.exs` - Tests for the custom StatusType
- `test/ash_sql_reproduction/user_query_test.exs` - Tests demonstrating the query issue

## Problematic Query

The issue manifests with queries like:

```elixir
# In User resource
read :available_users do
  filter(expr(status not in [:inactive, :suspended]))
end

# Or dynamically
User
|> Ash.Query.filter(status not in ^[:inactive, :suspended])
|> Domain.read()
```

## Reproduction Steps

1. Setup the project:
```bash
cd /Users/herman/Projects/_playground/ash_sql_reproduction
mix deps.get
mix compile
```

2. Run the tests to verify the StatusType works correctly:
```bash
mix test
```
The tests show that the StatusType correctly converts atoms to integers, but demonstrate the issue with query parameter conversion.

3. Test the problematic query to see the SQL generated:
```elixir
# In iex -S mix
AshSqlReproduction.UserActions.get_available_users()
AshSqlReproduction.UserActions.get_users_not_in_statuses([:inactive, :suspended])
```

4. To reproduce the upgrade issue:
   - Update ash_sql version in mix.exs to a newer version
   - Run `mix deps.update ash_sql`
   - Run `mix test` to see if the type conversion behavior changes
   - Test compilation and the above queries

## Expected Behavior

The queries should work correctly with custom Ash.Type enum values in NOT IN clauses.

## Actual Behavior

The issue is visible in the generated SQL query:

```sql
SELECT u0."id", u0."name", u0."status", u0."email", u0."inserted_at", u0."updated_at"
FROM "users" AS u0
WHERE (NOT (u0."status"::bigint = ANY($1)))
[["inactive", "suspended"]]
```

**Problem**: Type mismatch between database column and query parameters:
- Database column: `u0."status"::bigint` (integer type)
- Query parameters: `["inactive", "suspended"]` (string array)
- This creates: `bigint = ANY(string_array)` which fails

**Expected**: The atoms `[:inactive, :suspended]` should be converted to integers `[2, 4]` before being passed to the SQL query, resulting in:
```sql
WHERE (NOT (u0."status"::bigint = ANY($1))) [[2, 4]]
```

This type conversion issue is likely what breaks during ash_sql upgrades when parameter binding logic changes.

## Environment

- Elixir: 1.18.4
- Phoenix: 1.8.1
- Ash: 3.5.42
- Ash Postgres: 2.6.19
- Ash SQL: 0.2.93
