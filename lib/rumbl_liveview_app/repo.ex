defmodule RumblLiveviewApp.Repo do
  use Ecto.Repo,
    otp_app: :rumbl_liveview_app,
    adapter: Ecto.Adapters.Postgres
end
