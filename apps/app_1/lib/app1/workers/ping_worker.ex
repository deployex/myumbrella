defmodule App1.Workers.PingWorker do
  @moduledoc """
  Self-rescheduling job: each run persists a row and enqueues the next
  run, instead of relying on Oban.Plugins.Cron, so the interval can be a
  few seconds (useful while watching it tick across a hot upgrade).
  """
  use Oban.Worker, queue: :default, max_attempts: 5

  require Logger

  alias App1.HotUpgradePing
  alias App1.Repo

  @interval_seconds 5

  @impl Oban.Worker
  def perform(%Oban.Job{args: %{"tick" => tick}}) do
    %HotUpgradePing{}
    |> HotUpgradePing.changeset(%{tick: tick})
    |> Repo.insert!()

    Logger.info("#{__MODULE__} persisted ping tick=#{tick}")

    reschedule(tick + 1)
  end

  @doc "Starts the chain if no ping job is already in flight."
  def enqueue_first do
    %{"tick" => 1}
    |> new(
      unique: [fields: [:worker], period: :infinity, states: [:available, :scheduled, :executing]]
    )
    |> Oban.insert()
  end

  defp reschedule(next_tick) do
    %{"tick" => next_tick}
    |> new(schedule_in: @interval_seconds)
    |> Oban.insert()
  end
end
