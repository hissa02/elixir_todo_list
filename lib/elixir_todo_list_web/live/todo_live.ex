defmodule ElixirTodoListWeb.TodoLive do
  use ElixirTodoListWeb, :live_view

  alias ElixirTodoList.{Repo, Task}
  alias ElixirTodoListWeb.Layouts

  @impl true
  def mount(_params, _session, socket) do
    changeset = Task.changeset(%Task{}, %{})

    socket =
      socket
      |> assign(:form, to_form(changeset))
      |> stream(:tasks, Repo.all(Task))

    {:ok, socket}
  end

  @impl true
  def handle_event("save_task", %{"task" => task_params}, socket) do
    title = Map.get(task_params, "title", "") |> String.trim()
    task_params = Map.put(task_params, "title", title)

    changeset = Task.changeset(%Task{}, task_params)

    case Repo.insert(changeset) do
      {:ok, task} ->
        socket =
          socket
          |> stream_insert(:tasks, task)
          |> assign(:form, to_form(Task.changeset(%Task{}, %{})))
          |> put_flash(:info, "Tarefa adicionada com sucesso!")

        {:noreply, socket}

      {:error, changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

  @impl true
  def handle_event("toggle_task", %{"id" => id}, socket) do
    case Integer.parse(id) do
      {task_id, ""} ->
        case Repo.get(Task, task_id) do
          nil ->
            {:noreply, put_flash(socket, :error, "Tarefa não encontrada.")}

          task ->
            changeset =
              Task.changeset(task, %{completed: not task.completed})

            case Repo.update(changeset) do
              {:ok, updated_task} ->
                {:noreply, stream_insert(socket, :tasks, updated_task)}

              {:error, _changeset} ->
                {:noreply, put_flash(socket, :error, "Não foi possível atualizar a tarefa.")}
            end
        end

      _ ->
        {:noreply, put_flash(socket, :error, "Identificador de tarefa inválido.")}
    end
  end

  @impl true
  def handle_event("delete_task", %{"id" => id}, socket) do
    case Integer.parse(id) do
      {task_id, ""} ->
        case Repo.get(Task, task_id) do
          nil ->
            {:noreply, put_flash(socket, :error, "Tarefa não encontrada.")}

          task ->
            case Repo.delete(task) do
              {:ok, deleted_task} ->
                socket =
                  socket
                  |> stream_delete(:tasks, deleted_task)
                  |> put_flash(:info, "Tarefa excluída com sucesso!")

                {:noreply, socket}

              {:error, _changeset} ->
                {:noreply, put_flash(socket, :error, "Não foi possível excluir a tarefa.")}
            end
        end

      _ ->
        {:noreply, put_flash(socket, :error, "Identificador de tarefa inválido.")}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="w-full max-w-lg mx-auto mt-12 p-6 bg-white rounded-lg shadow-md">
        <h1 class="text-3xl font-bold mb-6 text-center text-gray-800">
          Minha Lista de Tarefas
        </h1>

        <.form
          for={@form}
          id="task-form"
          phx-submit="save_task"
          class="flex items-start gap-2 mb-6"
        >
          <div class="flex-1 min-w-0">
            <.input
              field={@form[:title]}
              type="text"
              placeholder="O que precisa ser feito?"
              class="input w-full"
              autocomplete="off"
            />
          </div>

          <button
            type="submit"
            class="px-4 py-2 bg-blue-500 text-white rounded hover:bg-blue-600"
          >
            Adicionar
          </button>
        </.form>

        <div class="mt-8">
          <ul id="task-list" phx-update="stream">
            <li id="tasks-empty" class="hidden only:block text-center text-gray-500 p-4">
              Nenhuma tarefa cadastrada.
            </li>

            <li
              :for={{dom_id, task} <- @streams.tasks}
              id={dom_id}
              class="flex justify-between items-center gap-3 p-3 border-b"
            >
              <label class="flex items-center gap-3 flex-1 min-w-0">
                <input
                  type="checkbox"
                  checked={task.completed}
                  phx-click="toggle_task"
                  phx-value-id={task.id}
                  aria-label={"Concluir tarefa: #{task.title}"}
                  class="h-5 w-5 cursor-pointer"
                />

                <span class={
                  if task.completed,
                    do: "line-through text-gray-500",
                    else: "text-gray-900"
                }>
                  {task.title}
                </span>
              </label>

              <button
                type="button"
                phx-click="delete_task"
                phx-value-id={task.id}
                class="px-3 py-1 bg-red-500 text-white rounded hover:bg-red-600"
              >
                Excluir
              </button>
            </li>
          </ul>
        </div>
      </div>
    </Layouts.app>
    """
  end
end
