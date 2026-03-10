defmodule RumblLiveviewAppWeb.Pages.ProfileLive do
  use RumblLiveviewAppWeb, :live_view

  alias RumblLiveviewApp.Context.Users
  alias RumblLiveviewApp.Schema.User

  alias RumblLiveviewAppWeb.NavComponent
  def mount(params, _session, socket) do
    user_id = String.to_integer(params["user_id"])
    user = RumblLiveviewApp.Context.Users.get_user(user_id)

    changeset = RumblLiveviewApp.Schema.User.update_changeset(user, %{})

    {:ok,
    assign(socket,
      current_user: user,
      current_path: "/profile",
      success: nil,
      form: to_form(changeset)
    )}
  end

  def handle_event("navigate", %{"path" => path}, socket) do
    {:noreply, push_navigate(socket, to: path)}
  end

  def handle_event("update_profile", %{"user" => user_params}, socket) do
    case Users.update_user(socket.assigns.current_user, user_params) do
      {:ok, user} ->
        changeset = User.update_changeset(user, %{})

        {:noreply,
          socket
          |> assign(current_user: user)
          |> assign(form: to_form(changeset))
          |> assign(success: "Profile updated successfully")
        }

      {:error, changeset} ->
        {:noreply,
          socket
          |> assign(form: to_form(changeset))
          |> assign(success: nil)
        }
    end
  end

  def render(assigns) do
    ~H"""
      <div class="min-h-screen flex flex-col bg-gray-50">
        <.live_component
          module={NavComponent}
          id="nav"
          current_path={@current_path}
          current_user={@current_user}
          links={[
            {"Dashboard", "/dashboard?user_id=#{@current_user.id}"},
            {"My Videos", "/my_videos?user_id=#{@current_user.id}"},
            {"Add Video", "/add_video?user_id=#{@current_user.id}"},
            {"Community", "/community?user_id=#{@current_user.id}"}
          ]}
        />

        <h1 class="text-2xl font-bold text-black mb-5 mt-15 text-blue-500 text-center">
          Profile
        </h1>

        <div class="container mx-auto text-center">
          <p class="text-black">
            Keep your personal details private. You can update your infromation in here.
          </p>
        </div>

        <div class="mt-6 sm:mx-auto sm:w-full sm:max-w-3xl bg-white shadow-lg rounded-lg p-6">
          <.form
            phx-submit="update_profile"
            for={@form}
          >
            <%=if @success do %>
              <div class="bg-green-100 text-green-800 p-3 rounded mb-4">
                <%= @success %>
              </div>
            <% end %>

            <label class="block text-base text-gray-900 mt-4">Name</label>
            <.input field={@form[:name]}
              type="text"
              class="mt-2 block w-full rounded-md bg-white px-3 py-1.5 text-base text-gray-900 outline-1 outline-offset-1 outline-gray-300 placeholder:text-gray-400 focus:outline-2 focus:-outline-offset-2 focus:outline-blue-600 sm:text-sm/6 dark:bg-white/5 dark:text-white dark:outline-white/10 dark:placeholder:text-gray-500 dark:focus:outline-blue-500"
            />

            <label class="block text-base text-gray-900 mt-4">Email</label>
            <.input field={@form[:email]}
              type="email"
              class="mt-2 block w-full rounded-md bg-white px-3 py-1.5 text-base text-gray-900 outline-1 outline-offset-1 outline-gray-300 placeholder:text-gray-400 focus:outline-2 focus:-outline-offset-2 focus:outline-blue-600 sm:text-sm/6 dark:bg-white/5 dark:text-white dark:outline-white/10 dark:placeholder:text-gray-500 dark:focus:outline-blue-500"
            />

            <button
              type="submit"
              class="bg-blue-600 w-full p-2 rounded-md text-white"
            >
              Update Profile
            </button>
          </.form>
        </div>
      </div>
    """
  end
end
