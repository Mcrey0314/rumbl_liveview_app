defmodule RumblLiveviewAppWeb.UserAuth do
  import Plug.Conn, except: [assign: 3]
  import Phoenix.LiveView
  import Phoenix.Component

  alias RumblLiveviewApp.Context.Users

  # Save login into session
  def log_in_user(socket, user) do
    socket
    |> put_session(:user_id, user.id)
  end

  # Load user from session
  def on_mount(:current_user, _params, session, socket) do
    user =
      case session["user_id"] do
        nil -> nil
        id -> Users.get_user(id)
      end

    {:cont, assign(socket, :current_user, user)}
  end

  # Require login
  def on_mount(:require_user, _params, session, socket) do
    case session["user_id"] do
      nil ->
        {:halt,
         socket
         |> put_flash(:error, "Please sign in")
         |> redirect(to: "/sign_in")}

      id ->
        user = Users.get_user(id)

        {:cont, assign(socket, :current_user, user)}
    end
  end
end
