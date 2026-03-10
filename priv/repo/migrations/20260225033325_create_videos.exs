defmodule RumblLiveviewApp.Repo.Migrations.CreateVideos do
  use Ecto.Migration

  def change do
    create table(:videos) do
      add :title, :string, null: false
      add :youtube_url, :string, null: false
      add :description, :text
      add :category, :string, null: false
      add :user_id, references(:users, on_delete: :delete_all), null: false

      timestamps()
    end

    create index(:videos, [:user_id])
    create index(:videos, [:category])
  end
end
