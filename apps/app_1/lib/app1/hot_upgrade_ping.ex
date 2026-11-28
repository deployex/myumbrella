defmodule App1.HotUpgradePing do
  use Ecto.Schema
  import Ecto.Changeset

  schema "hot_upgrade_pings" do
    field(:tick, :integer)

    timestamps(updated_at: false)
  end

  def changeset(ping, attrs) do
    ping
    |> cast(attrs, [:tick])
    |> validate_required([:tick])
  end
end
