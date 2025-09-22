defmodule AshSqlReproduction.Domain do
  use Ash.Domain

  resources do
    resource(AshSqlReproduction.User)
  end
end
