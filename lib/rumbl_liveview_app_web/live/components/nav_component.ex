defmodule RumblLiveviewAppWeb.NavComponent do
  use RumblLiveviewAppWeb, :live_component

  attr :links, :list, required: true
  attr :current_path, :string, required: true
  attr :current_user, :map, required: true

  def render(assigns) do
    ~H"""
    <nav class="relative bg-blue-800">
      <div class="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div class="flex h-16 items-center justify-between">

          <!-- Left Side -->
          <div class="flex items-center space-x-6">
            <h1 class="font-bold text-2xl text-white">Rumbl</h1>

            <div class="hidden sm:flex space-x-4">
              <%= for {label, path} <- @links do %>
                <button
                  phx-click="navigate"
                  phx-value-path={path}
                  class={nav_class(@current_path, path)}>
                  <%= label %>
                </button>
              <% end %>
            </div>
          </div>

          <!-- Right Side -->
          <div class="flex items-center space-x-4">

            <!-- User Initial -->
            <div class="h-8 w-8 rounded-full bg-white text-blue-800 flex items-center justify-center font-bold">
              <%= String.first(@current_user.name || "?") %>
            </div>

            <span class="hidden sm:block text-white font-medium">
              <%= @current_user.name %>
            </span>

            <div class="relative inline-block text-left">
              <!-- Trigger button -->
              <button type="button"
                      class="p-2 rounded hover:text-gray-200 focus:outline-none"
                      onclick="document.getElementById('dropdownMenu').classList.toggle('hidden')">
                <svg xmlns="http://www.w3.org/2000/svg"
                    fill="none" viewBox="0 0 24 24"
                    stroke-width="1.5" stroke="currentColor"
                    class="size-6">
                  <path stroke-linecap="round" stroke-linejoin="round"
                        d="M12 6.75a.75.75 0 1 1 0-1.5.75.75 0 0 1 0 1.5ZM12 12.75a.75.75 0 1 1 0-1.5.75.75 0 0 1 0 1.5ZM12 18.75a.75.75 0 1 1 0-1.5.75.75 0 0 1 0 1.5Z" />
                </svg>
              </button>

              <!-- Dropdown menu -->
              <div id="dropdownMenu"
                  class="hidden absolute right-0 mt-2 w-40 bg-white border border-gray-200 rounded shadow-lg">
                <div class="py-1 text-sm text-gray-700">
                  <button
                    phx-click="navigate"
                    phx-value-path={"/profile?user_id=#{@current_user.id}"}
                    class="w-full text-left px-4 py-2 hover:bg-gray-100">
                    Profile
                  </button>
                  <button phx-click="logout" class="w-full text-left px-4 py-2 hover:bg-gray-100">Logout</button>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </nav>
    """
  end

  defp nav_class(current, page) do
    base = "rounded-md px-3 py-2 text-sm font-medium"
    if current == page do
      "#{base} bg-blue-900 text-white"
    else
      "#{base} text-gray-300 hover:bg-white/10 hover:text-white"
    end
  end
end
