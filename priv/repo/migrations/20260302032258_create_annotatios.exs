defmodule RumblLiveviewApp.Repo.Migrations.CreateAnnotatios do
  use Ecto.Migration

  def change do
    create table(:annotations) do
      add :video_id, references(:videos, on_delete: :delete_all)
      add :user_id, references(:users, on_delete: :nilify_all)
      add :content, :text

      timestamps()
    end

    create index(:annotations, [:video_id])
    create index(:annotations, [:user_id])
  end
end
