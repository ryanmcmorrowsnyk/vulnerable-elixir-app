defmodule VulnerableElixirApp.MixProject do
  use Mix.Project

  def project do
    [
      app: :vulnerable_elixir_app,
      version: "0.1.0",
      elixir: "~> 1.8",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  def application do
    [
      mod: {VulnerableElixirApp.Application, []},
      extra_applications: [:logger, :runtime_tools]
    ]
  end

  # 40+ vulnerable Hex dependencies from 2019
  # Expected 200+ total vulnerabilities including transitive dependencies
  defp deps do
    [
      # Phoenix framework (old vulnerable version from 2019)
      {:phoenix, "~> 1.4.9"},
      {:phoenix_pubsub, "~> 1.1"},
      {:phoenix_ecto, "~> 4.0"},
      {:phoenix_html, "~> 2.13"},
      {:phoenix_live_reload, "~> 1.2", only: :dev},

      # Database
      {:ecto_sql, "~> 3.1"},
      {:postgrex, ">= 0.14.3"},
      {:myxql, "~> 0.2.0"},

      # HTTP
      {:plug_cowboy, "~> 2.0"},
      {:plug, "~> 1.8"},
      {:cowboy, "~> 2.6"},
      {:httpoison, "~> 1.5"},

      # JSON
      {:jason, "~> 1.1"},
      {:poison, "~> 3.1"},

      # Authentication/Security (old versions)
      {:comeonin, "~> 4.1"},
      {:bcrypt_elixir, "~> 2.0"},
      {:pbkdf2_elixir, "~> 1.0"},
      {:guardian, "~> 1.2"},
      {:joken, "~> 2.1"},

      # Redis
      {:redix, "~> 0.10.0"},

      # MongoDB
      {:mongodb, "~> 0.5.1"},

      # Elasticsearch
      {:elasticsearch, "~> 1.0"},

      # XML/YAML (vulnerable parsers)
      {:sweet_xml, "~> 0.6"},
      {:yamerl, "~> 0.7"},

      # Template engines
      {:eex, "~> 1.8"},

      # File upload
      {:arc, "~> 0.11"},
      {:arc_ecto, "~> 0.11"},

      # AWS
      {:ex_aws, "~> 2.1"},
      {:ex_aws_s3, "~> 2.0"},

      # Caching
      {:cachex, "~> 3.1"},
      {:con_cache, "~> 0.13"},

      # Job processing
      {:quantum, "~> 2.3"},

      # CSV
      {:csv, "~> 2.3"},

      # Email
      {:bamboo, "~> 1.2"},
      {:swoosh, "~> 0.23"},

      # Development/Testing
      {:gettext, "~> 0.17"},
      {:credo, "~> 1.1", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 0.5", only: [:dev], runtime: false}
    ]
  end
end
