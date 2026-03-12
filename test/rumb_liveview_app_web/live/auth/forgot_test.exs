defmodule RumbLiveviewAppWeb.Auth.ForgotTest do
  import Phoenix.LiveViewTest
  use RumblLiveviewAppWeb.ConnCase, async: true

  alias RumblLiveviewApp.Repo
  alias RumblLiveviewApp.Schema.User

  defmodule RumbLiveviewAppWeb.Auth.ForgotTest do
  import Phoenix.LiveViewTest
  use RumblLiveviewAppWeb.ConnCase, async: true

  alias RumblLiveviewApp.Repo
  alias RumblLiveviewApp.Schema.User

    describe "forgot feature" do
      setup %{conn: conn} do
        {:ok, view, _html} = live(conn, "/sign_in")
        %{view: view}
      end

      test "email cannot be empty", %{view: view} do
        view
        |> element("button[phx-click='open_forgot_modal']")
        |> render_click()

        html =
          view
          |> element("form[phx-submit='auth_email']")
          |> render_submit(%{
            "user" => %{"email" => ""}
          })

        assert html =~ "Email cannot be empty"
      end

      test "valid email show success modal", %{view: view} do
        user =
          %User{
            email: "mcreyes0314@gmail.com",
          }
          |> Repo.insert!()

        view
        |> element("button[phx-click='open_forgot_modal']")
        |> render_click()

        html =
          view
          |> element("form[phx-submit='auth_email']")
          |> render_submit(%{
            "user" => %{"email" => user.email}
          })

        assert html =~ "success"
      end

      test "invalid email", %{view: view} do
        view
        |> element("button[phx-click='open_forgot_modal']")
        |> render_click()

        html =
          view
            |> element("form[phx-submit='auth_email']")
            |> render_submit(%{"user" => %{"email" => "test@gmail.com"}})

        assert html =~ "Invalid email"
      end

      test "new passowrd cannot be empty", %{view: view} do
        user =
          %User{
            email: "mcreyes0314@gmail.com",
          }
          |> Repo.insert!()

        view
          |> element("button[phx-click='open_forgot_modal']")
          |> render_click()

        view
          |> element("form[phx-submit='auth_email']")
          |> render_submit(%{"user" => %{"email" => user.email}})

        html =
          view
            |> element("form[phx-submit='reset_password']")
            |> render_submit(%{ "user" => %{"new_password" => ""} })

        assert html =~ "New password cannot be empty"
      end

      test "password must be at least 8 characters", %{view: view} do
        user =
          %User{
            email: "mcreyes0314@gmail.com",
          }
          |> Repo.insert!()

        view
          |> element("button[phx-click='open_forgot_modal']")
          |> render_click()

        view
          |> element("form[phx-submit='auth_email']")
          |> render_submit(%{"user" => %{"email" => user.email}})

        html =
          view
            |> element("form[phx-submit='reset_password']")
            |> render_submit(%{"user" => %{"new_password" => "1234"}})
      end

      test "password reset successfully", %{view: view} do
        user =
          %User{
            email: "mcreyes0314@gmail.com"
          }
          |> Repo.insert!()

        view
          |> element("button[phx-click='open_forgot_modal']")
          |> render_click()

        view
          |> element("form[phx-submit='auth_email']")
          |> render_submit(%{"user" => %{"email" => user.email}})

        html =
          view
            |> element("form[phx-submit='reset_password']")
            |> render_submit(%{"user" => %{"new_password" => "12345678"}})

        assert html =~ "success"
      end
    end
  end
end
