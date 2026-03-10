defmodule RumblLiveviewAppWeb.Home.Index do
  use RumblLiveviewAppWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, socket}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen flex flex-col bg-gray-50">
      <%= home_header(assigns) %>
      <%= home_main(assigns) %>
      <%= home_footer(assigns) %>
    </div>
    """
  end

  # HEADER component
  defp home_header(assigns) do
    ~H"""
    <header class="bg-white shadow">
      <div  class="container mx-auto px-6 py-4 flex justify-between items-center">
        <h1 class="text-2xl font-bold text-blue-600">Rumbl</h1>

        <nav class="space-x-10">
          <a href="/sign_in" class="text-gray-600 hover:text-blue-600 font-medium">Sign in</a>
          <a href="/sign_up" class="bg-blue-600 text-white px-4 py-2 rounded hover:bg-blue-700">Sign up</a>
        </nav>
      </div>
    </header>
    """
  end

  # MAIN component
  defp home_main(assigns)do
    ~H"""
      <main class="flex-1">
        <section class="container mx-auto text-center py-10">
            <div class="py-16">
               <h1 class="py-4 font-bold text-black text-2xl">Welcome to Rumbl</h1>
               <p class="text-black">Watch videos together and share your thoughts in real-time. Add annotations to videos and see what others think!</p>
            </div>

            <div>
               <button onclick="window.location.href='/sign_up'" class="border border-blue-500 rounded-full px-12 py-4 text-blue-500 hover:bg-blue-500 hover:text-white transition">Get Started</button>
            </div>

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
        </section>
      </main>
    """
  end

  # CONTAINER component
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

  defp home_footer(assigns)do
    ~H"""
      <footer class="bg-blue-800 text-gray-300">
        <div class="container mx-auto px-6 py-6 text-center">
          <p>© 2026 Website Name. All rights reserved.</p>
        </div>
      </footer>
    """
  end
end
