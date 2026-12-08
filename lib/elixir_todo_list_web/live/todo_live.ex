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
                {:noreply, put_flash(socket, :error, "Erro ao atualizar tarefa.")}
            end
        end

      _ ->
        {:noreply, put_flash(socket, :error, "Identificador inválido.")}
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
                {:noreply, put_flash(socket, :error, "Erro ao excluir tarefa.")}
            end
        end

      _ ->
        {:noreply, put_flash(socket, :error, "Identificador inválido.")}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="w-full max-w-2xl mx-auto mt-10 p-6 sm:p-8 bg-base-100 rounded-2xl shadow-xl border border-base-300">
        <div class="mb-8 text-center">
          <h1 class="text-3xl font-bold text-primary">Minha Lista de Tarefas</h1>
          
          <p class="mt-2 text-base-content/60">Organize suas atividades do dia a dia.</p>
        </div>
        
        <.form
          for={@form}
          id="task-form"
          phx-submit="save_task"
          class="flex flex-wrap items-start gap-3 mb-8"
        >
          <div class="flex-1 min-w-0">
            <.input
              field={@form[:title]}
              type="text"
              placeholder="O que precisa ser feito?"
              class="input input-bordered w-full"
              autocomplete="off"
            />
          </div>
          
          <button
            type="submit"
            class="btn btn-primary"
            phx-disable-with="Salvando..."
          >
            + Adicionar
          </button>
        </.form>
        
        <div class="divider">Minhas tarefas</div>
        
        <ul id="task-list" phx-update="stream" class="space-y-3">
          <li
            id="tasks-empty"
            class="hidden only:block text-center text-base-content/50 p-8"
          >
            Nenhuma tarefa cadastrada.
          </li>
          
          <li
            :for={{dom_id, task} <- @streams.tasks}
            id={dom_id}
            class="flex justify-between items-center gap-3 p-4 bg-base-200 rounded-xl border border-base-300"
          >
            <label class="flex items-center gap-3 flex-1 min-w-0 cursor-pointer">
              <input
                type="checkbox"
                checked={task.completed}
                phx-click="toggle_task"
                phx-value-id={task.id}
                aria-label={"Alterar conclusão da tarefa: #{task.title}"}
                class="checkbox checkbox-primary"
              />
              <span class={
                if task.completed,
                  do: "line-through text-base-content/50 italic break-words",
                  else: "text-base-content font-medium break-words"
              }>
                {task.title}
              </span>
            </label>
            <span class={
              if task.completed,
                do: "badge badge-success badge-soft hidden sm:inline-flex",
                else: "badge badge-warning badge-soft hidden sm:inline-flex"
            }>
              {if task.completed, do: "Concluída", else: "Pendente"}
            </span>
            <button
              type="button"
              phx-click="delete_task"
              phx-value-id={task.id}
              class="btn btn-error btn-soft btn-sm"
            >
              Excluir
            </button>
          </li>
        </ul>
        
        <div class="mt-8 text-center text-xs text-base-content/50">
          Elixir · Phoenix LiveView · Ecto · SQLite
        </div>
      </div>
    </Layouts.app>
    """
  end
end
