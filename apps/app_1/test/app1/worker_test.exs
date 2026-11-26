defmodule App1.WorkerTest do
  use ExUnit.Case, async: true

  alias App1.Worker

  test "hot_upgrades starts at 0 for a worker that has not been hot-upgraded" do
    assert Worker.hot_upgrades() == 0
  end

  test "tick_count increments on each :schedule tick" do
    assert Worker.tick_count() >= 0

    send(Process.whereis(Worker), :schedule)

    count = Worker.tick_count()
    send(Process.whereis(Worker), :schedule)

    assert Worker.tick_count() == count + 1
  end

  test "code_change adds tick_count and hot_upgrades to pre-upgrade state missing those keys" do
    old_state = %{interval: 2_000}

    assert {:ok, %{interval: 2_000, tick_count: 0, hot_upgrades: 1}} =
             Worker.code_change("0.5.0", old_state, [])
  end

  test "code_change preserves an existing tick_count and increments hot_upgrades" do
    state = %{interval: 2_000, tick_count: 7, hot_upgrades: 2}

    assert {:ok, %{interval: 2_000, tick_count: 7, hot_upgrades: 3}} =
             Worker.code_change("0.5.0", state, [])
  end
end
