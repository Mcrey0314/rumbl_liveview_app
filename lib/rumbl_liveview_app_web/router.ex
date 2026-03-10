defmodule RumblLiveviewAppWeb.Router do
  use RumblLiveviewAppWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {RumblLiveviewAppWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end


  scope "/", RumblLiveviewAppWeb do
    pipe_through :browser

    live "/", Home.Index
    live "/sign_in", Auth.SignIn
    live "/sign_up", Auth.SignUp
    live "/dashboard", Pages.DashboardLive
    live "/add_video", Pages.AddVideoLive
    live "/my_videos", Pages.MyVideosLive
    live "/community", Pages.CommunityLive
    live "/profile", Pages.ProfileLive
  end

  # Other scopes may use custom stacks.
  # scope "/api", RumblLiveviewAppWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:rumbl_liveview_app, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: RumblLiveviewAppWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
