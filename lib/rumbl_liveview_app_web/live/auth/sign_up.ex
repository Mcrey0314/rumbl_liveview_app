defmodule RumblLiveviewAppWeb.Auth.SignUp do
  use RumblLiveviewAppWeb, :live_view
  alias RumblLiveviewApp.Context.Users

  def mount(_params, _session, socket) do
    {:ok, assign(socket,
      changeset: %{},
      success: nil,
      error: nil
      )}
  end

  def render(assigns) do
    ~H"""
      <div>
        <%= sign_up_layout(assigns) %>
      </div>
    """
  end

  defp sign_up_layout(assigns) do
    ~H"""
      <div class="flex min-h-full flex-col px-6 py-12 lg:px-8">
        <div class="mt-20 text-center">
          <h1 class="text-2xl font-bold text-gray-900 dark:text-white">Sign up</h1>
          <p class="mt-2 text-gray-600">Join Rumbl and start sharing videos!</p>
      </div>

      <div class="mt-6 sm:mx-auto sm:w-full sm:max-w-lg">
          <a href="/"
            class="flex items-center gap-2 font-semibold sm:text-sm/6 text-blue-600 hover:text-blue-500 dark:text-indigo-400 dark:hover:text-blue-300">
            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24"
                stroke-width="1.5" stroke="currentColor" class="size-6">
              <path stroke-linecap="round" stroke-linejoin="round"
                    d="m2.25 12 8.954-8.955c.44-.439 1.152-.439 1.591 0L21.75 12M4.5 9.75v10.125c0 .621.504 1.125 1.125 1.125H9.75v-4.875c0-.621.504-1.125 1.125-1.125h2.25c.621 0 1.125.504 1.125 1.125V21h4.125c.621 0 1.125-.504 1.125-1.125V9.75M8.25 21h8.25" />
            </svg>
            Back Home
          </a>
      </div>

      <div class="mt-6 sm:mx-auto sm:w-full sm:max-w-lg bg-white dark:bg-gray-800 shadow-lg rounded-lg p-6">
        <%= for {type, msg} <- @flash do %>
          <div class={"mb-4 px-4 py-2 rounded " <>
            (if type == :info, do: "bg-green-100 text-green-800", else: "bg-red-100 text-red-800")}>
            <%= msg %>
          </div>
        <% end %>

        <%= if @success do %>
          <div class="mb-4 px-4 py-2 rounded bg-green-100 text-green-800">
            <%= @success %>
          </div>
        <% end %>

        <%= if @error do %>
          <div class="mb-4 px-4 py-2 rounded bg-red-100 text-red-800">
            <%= @error %>
          </div>
        <% end %>

        <form method="POST" phx-submit="register">
          <label class="block text-sm font-medium text-gray-900 dark:text-gray-100 mt-2">Name</label>
          <input
            placeholder="Enter your name"
            name="user[name]"
            type="text"
            required
            class="mt-2 block w-full rounded-md bg-white px-3 py-1.5 text-base text-gray-900 outline-1 outline-offset-1 outline-gray-300 placeholder:text-gray-400 focus:outline-2 focus:-outline-offset-2 focus:outline-blue-600 sm:text-sm/6 dark:bg-white/5 dark:text-white dark:outline-white/10 dark:placeholder:text-gray-500 dark:focus:outline-blue-500"
          />

          <label class="block text-sm font-medium text-gray-900 dark:text-gray-100 mt-2">Email</label>
          <input
            placeholder="Enter your email"
            name="user[email]"
            type="email"
            required
            class="mt-2 block w-full rounded-md bg-white px-3 py-1.5 text-base text-gray-900 outline-1 outline-offset-1 outline-gray-300 placeholder:text-gray-400 focus:outline-2 focus:-outline-offset-2 focus:outline-blue-600 sm:text-sm/6 dark:bg-white/5 dark:text-white dark:outline-white/10 dark:placeholder:text-gray-500 dark:focus:outline-blue-500"
          />

          <label class="block text-sm font-medium text-gray-900 dark:text-gray-100 mt-2">Password</label>
          <input
            placeholder="Enter your password"
            name="user[password]"
            type="password"
            required
            class="mt-2 block w-full rounded-md bg-white px-3 py-1.5 text-base text-gray-900 outline-1 outline-offset-1 outline-gray-300 placeholder:text-gray-400 focus:outline-2 focus:-outline-offset-2 focus:outline-blue-600 sm:text-sm/6 dark:bg-white/5 dark:text-white dark:outline-white/10 dark:placeholder:text-gray-500 dark:focus:outline-blue-500"
          />

          <button type="submit" class="mt-6 w-full rounded-md bg-blue-600 px-3 py-1.5 text-white hover:bg-indigo-500">Sign up</button>
        </form>

        <div class="mt-4 text-center">
          <p>Already have an account?</p>
          <a  href="/sign_in" class="font-semibold text-blue-600 hover:text-blue-500 dark:text-indigo-400 dark:hover:text-blue-300">Sign in</a>
        </div>
      </div>
    </div>
    """
  end

  def handle_event("register", %{"user" => params}, socket) do
    case Users.register_user(params) do
      {:ok, _user} ->
        # Assign success message
        socket = assign(socket,
          success: "Account created! You can now log in.",
          error: nil,
          changeset: %{}
        )

        # Schedule message to clear success after 4 seconds
        Process.send_after(self(), :clear_success, 4000)

        {:noreply, socket}

      {:error, changeset} ->
        {:noreply,
        assign(socket,
          error: "Failed to create account. Email might be taken.",
          success: nil,
          changeset: changeset
        )}
    end
  end

  def handle_info(:clear_success, socket) do
    {:noreply, assign(socket, success: nil)}
  end
end
