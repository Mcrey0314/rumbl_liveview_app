defmodule RumblLiveviewAppWeb.Pages.DashboardLive do
  use RumblLiveviewAppWeb, :live_view

  alias RumblLiveviewAppWeb.NavComponent

  def mount(params, _session, socket) do
    user_id = String.to_integer(params["user_id"])

    user = RumblLiveviewApp.Context.Users.get_user(user_id)

    {:ok, assign(
      socket,
      current_user: user,
      current_path: "/dashboard"
    )}
  end

  def handle_event("logout", _, socket) do
    {:noreply, push_navigate(socket, to: "/")}
  end

  def handle_event("profile", _, socket) do
    {:noreply, push_navigate(socket, to: "/profile?user_id=#{socket.assigns.current_user.id}")}
  end

  def handle_event("navigate", %{"path" => path}, socket) do
    {:noreply, push_navigate(socket, to: path)}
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

      <div class="container mx-auto text-center m-32">
        <h2 class="mt-2 text-xl font-bold py-4 text-blue-600">
          Welcome to Rumbl, <%= @current_user.name %>
        </h2>

        <p class="text-black">Watch videos together and share your thoughts in real-time. Add annotations to videos and see what others think!</p>

        <div class="py-20 grid grid-cols-1 md:grid-cols-3 gap-8">
          <.home_container
            title="Share Videos"
            description="Add YouTube videos and share them with the community."
            icon="hero-tv"
          />

          <.home_container
            title="Real-time Annotations"
            description="Add comments at specific moments while watching videos."
            icon="hero-chat-bubble-left-right"
          />

          <.home_container
            title="Watch Together"
            description="See annotations from other users in real-time."
            icon="hero-user-group"
          />
        </div>
      </div>
    </div>
  """
  end

  defp home_container(assigns)do
    ~H"""
      <div class="py-12 px-10 rounded-lg shadow-md text-center bg-gray-50">
        <div class="flex justify-center mb-4">
          <.icon name={@icon} class="w-10 h-10 text-blue-500" />
        </div>
        <h2 class="font-bold py-2 text-blue-500"><%= @title %></h2>
        <p class="text-black"><%= @description %></p>
      </div>
    """
  end
end
