defmodule VulnerableElixirApp.Application do
  use Application

  def start(_type, _args) do
    children = [
      {Plug.Cowboy, scheme: :http, plug: VulnerableElixirApp.Router, options: [port: 4000]}
    ]

    opts = [strategy: :one_for_one, name: VulnerableElixirApp.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
