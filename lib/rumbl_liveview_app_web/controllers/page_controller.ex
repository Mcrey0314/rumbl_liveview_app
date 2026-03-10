defmodule RumblLiveviewAppWeb.PageController do
  use RumblLiveviewAppWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
