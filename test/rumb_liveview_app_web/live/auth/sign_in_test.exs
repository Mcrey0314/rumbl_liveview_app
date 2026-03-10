defmodule RumblLiveviewAppWeb.Auth.SignInTest do
  use RumblLiveviewAppWeb.ConnCase
  import Phoenix.LiveViewTest

  alias RumblLiveviewApp.Repo
  alias RumblLiveviewApp.Schema.User

  test "login succeeds with valid credentials", %{conn: conn} do
    user =
      Repo.insert!(%User{
        email: "test@email.com",
        password_hash: Bcrypt.hash_pwd_salt("password123")
      })

    {:ok, view, _html} = live(conn, "/sign_in")

    view
    |> element("form")
    |> render_submit(%{
      "user" => %{
        "email" => user.email,
        "password" => "password123"
      }
    })

    assert_redirect(view, "/dashboard?user_id=#{user.id}")
  end
end
