defmodule AshSqlReproductionWeb.ErrorJSONTest do
  use AshSqlReproductionWeb.ConnCase, async: true

  test "renders 404" do
    assert AshSqlReproductionWeb.ErrorJSON.render("404.json", %{}) == %{
             errors: %{detail: "Not Found"}
           }
  end

  test "renders 500" do
    assert AshSqlReproductionWeb.ErrorJSON.render("500.json", %{}) ==
             %{errors: %{detail: "Internal Server Error"}}
  end
end
