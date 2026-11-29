defmodule App1.MixProject do
  use Mix.Project

  def project do
    [
      app: :app_1,
      version: Mix.Shared.version(),
      build_path: "../../_build",
      config_path: "../../config/config.exs",
      deps_path: "../../deps",
      lockfile: "../../mix.lock",
      elixir: Mix.Shared.elixir(),
      elixirc_paths: Mix.Shared.elixirc_paths(),
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      test_coverage: Mix.Shared.test_coverage()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger, :observer, :mnesia],
      mod: {App1.Application, []}
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:ecto_sql, "~> 3.14"},
      {:postgrex, "~> 0.23.0"},
      {:oban, "~> 2.24"},
      # Reports this node's queues to DeployEx's Oban page
      {:oban_met, "~> 1.3"}
    ]
  end
end
