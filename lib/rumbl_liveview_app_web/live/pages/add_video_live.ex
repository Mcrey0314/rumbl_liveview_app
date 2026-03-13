defmodule RumblLiveviewAppWeb.Pages.AddVideoLive do
  use RumblLiveviewAppWeb, :live_view

  alias RumblLiveviewAppWeb.NavComponent
  alias RumblLiveviewApp.Schema.Video
  alias RumblLiveviewApp.Context.Videos

  # Mount
  def mount(params, _session, socket) do
    user_id =
      case params["user_id"] do
        nil -> nil
        id -> String.to_integer(id)
      end

    user =
      if user_id do
        RumblLiveviewApp.Context.Users.get_user(user_id)
      else
        nil
      end

    if user == nil do
      {:ok, redirect(socket, to: "/sign_in")}
    else

      changeset = Video.changeset(%Video{}, %{})

      {:ok,
      assign(socket,
        current_user: user,
        user_id: user.id,
        current_path: "/add_video",
        form: to_form(changeset)
      )}
    end
  end

  # render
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
        Add Video
      </h1>

      <div class="container mx-auto text-center">
        <p class="text-black">
          Share a YouTube video with the community
        </p>
      </div>

      <div class="mt-6 sm:mx-auto sm:w-full sm:max-w-3xl bg-white shadow-lg rounded-lg p-6">
        <%= if @flash["info"] do %>
          <div class="mb-4 px-4 py-2 rounded bg-green-100 text-green-800">
            <%= @flash["info"] %>
          </div>
        <% end %>

        <.form
          for={@form}
          phx-submit="save"
          phx-change="validate"
          phx-debounce="300"
        >

          <label class="block text-base text-gray-900 mt-4">Title</label>
          <.input
            field={@form[:title]}
            type="text"
            class="mt-2 mb-2 block w-full rounded-md bg-white px-3 py-1.5 text-base text-gray-900 outline-1 outline-offset-1 outline-gray-300 placeholder:text-gray-400 focus:outline-2 focus:-outline-offset-2 focus:outline-blue-600 sm:text-sm/6 dark:bg-white/5 dark:text-white dark:outline-white/10 dark:placeholder:text-gray-500 dark:focus:outline-blue-500"
          />

          <label class="block text-base text-gray-900 mt-4">Youtube URL</label>
          <.input
            field={@form[:youtube_url]}
            type="text"
            class="mt-2 mb-2 block w-full rounded-md bg-white px-3 py-1.5 text-base text-gray-900 outline-1 outline-offset-1 outline-gray-300 placeholder:text-gray-400 focus:outline-2 focus:-outline-offset-2 focus:outline-blue-600 sm:text-sm/6 dark:bg-white/5 dark:text-white dark:outline-white/10 dark:placeholder:text-gray-500 dark:focus:outline-blue-500"
          />

          <label class="block text-base text-gray-900 mt-4">Description</label>
          <.input
            field={@form[:description]}
            type="text"
            class="mt-2 mb-2 block w-full rounded-md bg-white px-3 py-1.5 text-base text-gray-900 outline-1 outline-offset-1 outline-gray-300 placeholder:text-gray-400 focus:outline-2 focus:-outline-offset-2 focus:outline-blue-600 sm:text-sm/6 dark:bg-white/5 dark:text-white dark:outline-white/10 dark:placeholder:text-gray-500 dark:focus:outline-blue-500"
          />

          <label class="block text-base text-gray-900 mt-4">Category</label>
          <.input
            field={@form[:category]}
            type="select"
            options={[
              {"-- Select Category --", ""},
              {"Action", "Action"},
              {"Comedy", "Comedy"},
              {"Documentary", "Documentary"},
              {"Drama", "Drama"},
              {"Educational", "Educational"},
              {"Music", "Music"},
              {"Romance", "Romance"},
              {"Sci-Fi", "Sci-Fi"}
            ]}
            class="mt-2 mb-2 block w-full rounded-md bg-white px-3 py-1.5 text-base text-gray-900 outline-1 outline-offset-1 outline-gray-300 placeholder:text-gray-400 focus:outline-2 focus:-outline-offset-2 focus:outline-blue-600 sm:text-sm/6 dark:bg-white/5 dark:text-white dark:outline-white/10 dark:placeholder:text-gray-500 dark:focus:outline-blue-500"
          />

          <button type="submit" class="mt-6 w-full rounded-md bg-blue-600 px-3 py-1.5 text-white">
            Save Video
          </button>
        </.form>
      </div>
    </div>
    """
  end

  # events
  def handle_event("logout", _, socket) do
    {:noreply, push_navigate(socket, to: "/")}
  end

  def handle_event("profile", _, socket) do
    {:noreply, push_navigate(socket, to: "/profile?user_id=#{socket.assigns.current_user.id}")}
  end

  def handle_event("navigate", %{"path" => path}, socket) do
    {:noreply, push_navigate(socket, to: path)}
  end

  def handle_event("save", %{"video" => params}, socket) do
    user_id = socket.assigns.current_user.id
    params = Map.put(params, "user_id", user_id)

    case Videos.create_video(params) do
      {:ok, _video} ->
        {:noreply,
          socket
          |> put_flash(:info, "Video saved successfully!")
          |> assign(form: to_form(Video.changeset(%Video{}, %{})))
        }

      {:error, changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  # validate form
  def handle_event("validate", %{"video" => params}, socket) do

    changeset =
      socket.assigns.form.source
      |> Video.changeset(params)
      |> dbg()
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, form: to_form(changeset))}
  end
end
