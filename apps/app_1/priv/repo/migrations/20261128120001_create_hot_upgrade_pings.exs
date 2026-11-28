defmodule App1.Repo.Migrations.CreateHotUpgradePings do
  use Ecto.Migration

  def change do
    create table(:hot_upgrade_pings) do
      add(:tick, :integer, null: false)

      timestamps(updated_at: false)
    end
  end
end
