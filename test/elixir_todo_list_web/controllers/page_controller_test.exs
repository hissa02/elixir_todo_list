defmodule ElixirTodoListWeb.PageControllerTest do
  use ElixirTodoListWeb.ConnCase

  test "GET / exibe a lista de tarefas", %{conn: conn} do
    conn = get(conn, ~p"/")
    html = html_response(conn, 200)

    assert html =~ "Minha Lista de Tarefas"
    assert html =~ "task-list"
    assert html =~ "Nenhuma tarefa cadastrada."
    assert html =~ "Adicionar"
  end
end
