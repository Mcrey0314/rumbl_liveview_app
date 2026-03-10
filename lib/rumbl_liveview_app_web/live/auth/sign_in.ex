defmodule RumblLiveviewAppWeb.Auth.SignIn do
  use RumblLiveviewAppWeb, :live_view

  alias RumblLiveviewApp.Context.Users
  alias RumblLiveviewApp.Schema.User

  def mount(_params, _session, socket) do

    login_changeset = User.login_changeset(%User{}, %{})

    {:ok,
     assign(socket,
       show_forgot_modal: false,
       show_success_modal: false,
       show_success_reset_modal: false,
       current_user: nil,
       success_reset: nil,
       forgot_error: nil,
       reset_error: nil,
       form: to_form(login_changeset)
     )}
  end

  def render(assigns) do
    ~H"""
      <div class="min-h-screen flex flex-col bg-gray-50">
        <%= sign_in_layout(assigns) %>
      </div>

      <%= if @show_forgot_modal do %>
        <%= show_forgot_modal(assigns) %>
      <% end %>

      <%= if @show_success_modal do %>
        <%= show_success_modal(assigns) %>
      <% end %>

      <%= if @show_success_reset_modal do %>
        <%= show_success_reset_modal(assigns) %>
      <% end %>
    """
  end

  def show_forgot_modal(assigns) do
    ~H"""
      <div class="fixed inset-0 z-50 flex items-center justify-center bg-black/50">
        <div class="bg-white rounded-lg shadow-xl w-full max-w-lg p-6">

          <form phx-submit="auth_email">
            <h1 class="text-lg text-blue-600 text-center m-2 font-semibold">Forgot Password</h1>
            <p class="text-center text-gray-600">Enter your email to reset your password</p>

            <label class="block text-sm text-gray-900 mt-4">Email</label>
            <input
              placeholder="Enter your email"
              name="user[email]"
              type="email"
              class="mt-2 block w-full rounded-md bg-white px-3 py-1.5 text-base text-gray-900 outline-1 outline-offset-1 outline-gray-300 placeholder:text-gray-400 focus:outline-2 focus:-outline-offset-2 focus:outline-blue-600 sm:text-sm/6 dark:bg-white/5 dark:text-white dark:outline-white/10 dark:placeholder:text-gray-500 dark:focus:outline-blue-500"
            />

            <%= if @forgot_error do %>
              <p class="text-red-500 text-sm text-center mt-2">
                <%= @forgot_error %>
              </p>
            <% end %>

            <div class="mt-6 flex justify-end gap-2">
              <button class="p-2 bg-gray-200 w-24 rounded-md font-semibold hover:bg-gray-300"
                phx-click="close_forgot_modal"
                type="button">
                Close
              </button>
              <button class="p-2 bg-blue-600 w-24 rounded-md font-semibold text-white hover:bg-blue-500"
                type="submit">
                Next
              </button>
            </div>

          </form>
        </div>
      </div>
    """
  end

  def show_success_modal(assigns) do
    ~H"""
      <div class="fixed inset-0 z-50 flex items-center justify-center bg-black/50">
        <div class="bg-white rounded-lg shadow-xl w-full max-w-lg p-6">
          <form phx-submit="reset_password">
            <h1 class="text-lg text-blue-600 text-center m-2 font-semibold">Forgot Password</h1>
            <p class="text-center text-gray-600">Reset your password</p>

            <label class="block text-sm text-gray-900 mt-4">New Password</label>

            <input
              placeholder="Enter new password"
              name="user[new_password]"
              type="password"
              class="mt-2 block w-full rounded-md bg-white px-3 py-1.5 text-base text-gray-900 outline-1 outline-offset-1 outline-gray-300 placeholder:text-gray-400 focus:outline-2 focus:-outline-offset-2 focus:outline-blue-600 sm:text-sm/6 dark:bg-white/5 dark:text-white dark:outline-white/10 dark:placeholder:text-gray-500 dark:focus:outline-blue-500"
            />

            <%= if @reset_error do %>
              <p class="text-red-500 text-sm text-center mt-2">
                <%= @reset_error %>
              </p>
            <% end %>

            <div class="mt-6 flex justify-end gap-2">
              <button class="p-2 bg-gray-200 w-24 rounded-md font-semibold hover:bg-gray-300"
                phx-click="cancel_success_modal"
                type="button">
                Cancel
              </button>
              <button class="p-2 bg-blue-600 w-24 rounded-md font-semibold text-white hover:bg-blue-500"
                type="submit">
                Reset
              </button>
            </div>

          </form>
        </div>
      </div>
    """
  end

  attr :success_reset, :string, default: nil
  def show_success_reset_modal(assigns) do
    ~H"""
      <div class="fixed inset-0 z-50 flex items-center justify-center bg-black/50">
        <div class="bg-white rounded-lg shadow-xl w-full max-w-lg p-6">
            <h1 class="text-lg text-blue-600 text-center m-2 font-semibold">Forgot Password</h1>
            <%= if @success_reset do %>
              <div class="mb-4 px-4 py-2 flex flex-col items-center justify-center">
                <svg xmlns="http://www.w3.org/2000/svg"
                    fill="none" viewBox="0 0 24 24"
                    stroke-width="1.5"
                    stroke="currentColor"
                    class="size-10 text-emerald-600 mt-4 mb-2">
                  <path stroke-linecap="round" stroke-linejoin="round"
                        d="M9 12.75 11.25 15 15 9.75M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z" />
                </svg>
                <span class="text-md font-semibold text-black">
                  <%= @success_reset %>
                </span>
                <p>You can now successfully login. Pleace proceed to sign in</p>
              </div>
            <% end %>

            <div class="mt-4 flex justify-end gap-2">
              <button class="mt-6 w-full rounded-md bg-blue-600 px-3 py-1.5 text-white hover:bg-blue-500"
                phx-click="close_success_reset_modal"
                type="button"

              >
                Back to Sign in
              </button>
            </div>
        </div>
      </div>
    """
  end

  defp sign_in_layout(assigns) do
    ~H"""
    <div class="flex min-h-full flex-col px-6 py-12 lg:px-8">
      <div class="mt-20 text-center">
        <h1 class="text-2xl font-bold text-gray-900 dark:text-white">Sign in</h1>
        <p class="mt-2 text-gray-600">Welcome back to Rumbl!</p>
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
        <.form
          for={@form}
          phx-submit="login"
        >
          <label class="block text-sm font-medium text-gray-900 dark:text-gray-100 mt-2">Email</label>
          <.input
            field={@form[:email]}
            type="email"
            placeholder="Enter your email"
            class="mt-2 block w-full rounded-md bg-white px-3 py-1.5 text-base text-gray-900 outline-1 outline-offset-1 outline-gray-300 placeholder:text-gray-400 focus:outline-2 focus:-outline-offset-2 focus:outline-blue-600 sm:text-sm/6 dark:bg-white/5 dark:text-white dark:outline-white/10 dark:placeholder:text-gray-500 dark:focus:outline-blue-500"
          />

          <label class="block text-sm font-medium text-gray-900 dark:text-gray-100 mt-4">Password</label>
          <.input
            placeholder="Enter your password"
            field={@form[:password]}
            type="password"
            class="mt-2 block w-full rounded-md bg-white px-3 py-1.5 text-base text-gray-900 outline-1 outline-offset-1 outline-gray-300 placeholder:text-gray-400 focus:outline-2 focus:-outline-offset-2 focus:outline-blue-600 sm:text-sm/6 dark:bg-white/5 dark:text-white dark:outline-white/10 dark:placeholder:text-gray-500 dark:focus:outline-blue-500"
          />

          <button type="submit" class="mt-6 w-full rounded-md bg-blue-600 px-3 py-1.5 text-white hover:bg-blue-500">
            Sign in
          </button>
        </.form>

        <div class="mt-4 text-center">
          <p>Don't have an account?</p>
          <a href="/sign_up" class="font-semibold text-blue-600 hover:text-blue-500 dark:text-indigo-400 dark:hover:text-blue-300">
            Sign up
          </a>
        </div>

        <div class="mt-2 text-center">
          <button
            type="button"
            phx-click="open_forgot_modal"
            class="font-semibold text-blue-600 hover:text-blue-500 dark:text-indigo-400 dark:hover:text-blue-300">
            Forgot password?
          </button>
        </div>
      </div>
    </div>
    """
  end

  def handle_event("login", %{"user" => user_params}, socket) do
    # Build a login changeset to validate presence/format
    changeset = User.login_changeset(%User{}, user_params)

    if changeset.valid? do
      # Only attempt authentication if fields are filled correctly
      case Users.authenticate_user(user_params["email"], user_params["password"]) do
        {:ok, user} ->
          {:noreply,
            socket
            |> put_flash(:info, "Welcome back #{user.name}!")
            |> redirect(to: "/dashboard?user_id=#{user.id}")
          }

        :error ->
          # Add invalid login error only if fields are filled
          changeset =
            changeset
            |> Ecto.Changeset.add_error(:email, "Invalid email or password")
            |> Map.put(:action, :insert)

          {:noreply,
            socket
            |> assign(form: to_form(changeset))
          }
      end
    else
      # Fields are missing or invalid, just assign the changeset
      {:noreply,
        socket
        |> assign(form: to_form(changeset |> Map.put(:action, :insert)))
      }
    end
  end

  def handle_event("auth_email", %{"user" => %{"email" => email}}, socket) do
    cond do
      email == "" ->
        Process.send_after(self(), :clear_forgot_error, 3_000)

        {:noreply, assign(socket, forgot_error: "Email cannot be empty")}

    true ->
      case Users.get_user_by_email(email) do
        {:ok, user} ->
          {:noreply,
          socket
          |> assign(show_forgot_modal: false)
          |> assign(current_user: user)
          |> assign(show_success_modal: true)
          |> assign(forgot_error: nil)}

        :error ->
          Process.send_after(self(), :clear_forgot_error, 3_000)

          {:noreply, assign(socket, forgot_error: "Invalid email")}
      end
    end
  end

  def handle_event("reset_password", %{"user" => %{"new_password" => new_password}}, %{assigns: %{current_user: user}} = socket) do
    cond do
      new_password == "" ->
        Process.send_after(self(), :clear_reset_error, 3_000)
        {:noreply, assign(socket, reset_error: "New password cannot be empty.")}

      String.length(new_password) < 8 ->
        Process.send_after(self(), :clear_reset_error, 3_000)
        {:noreply, assign(socket, reset_error: "Password must be at least 8 characters")}

      true ->
        case Users.update_password(user, new_password) do
          {:ok, _updated_user} ->
            {:noreply,
            socket
            |> assign(show_success_modal: false)
            |> assign(show_success_reset_modal: true)
            |> assign(success_reset: "Password reset successfully")
            |> assign(current_user: nil)
            |> assign(reset_error: nil)}

          {:error, _changeset} ->
            Process.send_after(self(), :clear_reset_error, 3_000)
            {:noreply, assign(socket, reset_error: "Failed to reset password")}
      end
    end
  end

  def handle_event("open_forgot_modal", _, socket) do
    {:noreply, assign(socket, show_forgot_modal: true)}
  end

  def handle_event("close_forgot_modal", _, socket) do
    {:noreply,
      socket
      |> assign(show_forgot_modal: false)
      |> assign(forgot_error: nil)
    }
  end

  def handle_event("cancel_success_modal", _, socket) do
    {:noreply, assign(socket, show_success_modal: false)}
  end

  def handle_event("close_success_reset_modal", _, socket) do
    {:noreply,
      socket
      |> assign(show_success_reset_modal: false)
      |> assign(reset_error: nil)
    }
  end

  def handle_info(:clear_forgot_error, socket) do
    {:noreply, assign(socket, forgot_error: nil)}
  end

  def handle_info(:clear_reset_error, socket) do
    {:noreply, assign(socket, reset_error: nil)}
  end

  def handle_info(:clear_login_errors, socket) do
    {:noreply,
      socket
      |> assign(
        email_error: nil,
        password_error: nil,
        login_error: nil
      )
    }
  end
end
