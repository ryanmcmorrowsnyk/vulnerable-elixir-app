defmodule VulnerableElixirApp.MixProject do
  use Mix.Project
  def project, do: [app: :vulnerable_elixir_app, version: "0.1.0", elixir: "~> 1.8"]
  def application, do: [extra_applications: [:logger]]
  defp deps, do: [
    {:phoenix, "~> 1.4.9"},
    {:phoenix_ecto, "~> 4.0"},
    {:ecto_sql, "~> 3.1"},
    {:postgrex, ">= 0.14.3"},
    {:plug_cowboy, "~> 2.0"},
    {:jason, "~> 1.1"},
    {:httpoison, "~> 1.5"}
  ]
end
