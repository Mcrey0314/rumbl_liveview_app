defmodule RumblLiveviewApp.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      RumblLiveviewAppWeb.Telemetry,
      RumblLiveviewApp.Repo,
      {DNSCluster, query: Application.get_env(:rumbl_liveview_app, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: RumblLiveviewApp.PubSub},
      # Start a worker by calling: RumblLiveviewApp.Worker.start_link(arg)
      # {RumblLiveviewApp.Worker, arg},
      # Start to serve requests, typically the last entry
      RumblLiveviewAppWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: RumblLiveviewApp.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    RumblLiveviewAppWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
