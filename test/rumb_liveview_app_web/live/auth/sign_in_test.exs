defmodule RumbLiveviewAppWeb.Auth.SignInTest do
  use RumblLiveviewAppWeb.ConnCase, async: true
  import Phoenix.LiveViewTest

  alias RumblLiveviewApp.Repo
  alias RumblLiveviewApp.Schema.User

  describe "sign in feature" do
    setup %{conn: conn} do
      {:ok, view, _html} = live(conn, "/sign_in")
      %{view: view, conn: conn}
    end

    test "login succeeds with valid credentials", %{view: view} do
      user =
        %User{
          name: "Claire",
          email: "mcreyes0314@gmail.com",
          password_hash: Bcrypt.hash_pwd_salt("12345678")
        }
        |> Repo.insert!()

        view
          |> element("form")
          |> render_submit(%{
              "user" => %{
                "email" => user.email,
                "password" => "12345678"
              }
          })
        assert_redirect(view, "/dashboard?user_id=#{user.id}")
    end

    test "login fails with incorrect password", %{view: view} do
      user =
        %User {
          name: "Claire",
          email: "mcreyes0314@gmail.com",
          password_hash: Bcrypt.hash_pwd_salt("12345678")
        }
        |> Repo.insert!()

      html =
        view
          |> element("form")
          |> render_submit(%{
              "user" => %{
                "email" => user.email,
                "password" =>  "test1234"
              }
          })

      assert html =~ "Invalid email or password"
    end
  end
end
