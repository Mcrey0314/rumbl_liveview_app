defmodule RumblLiveviewApp.Repo.Migrations.CreateCommunityVideos do
  use Ecto.Migration

  def change do
    create table(:community_videos) do
      add :video_id, references(:videos, on_delete: :delete_all)
      add :shared_by_user_id, references(:users, on_delete: :nilify_all)

      timestamps()
    end

    create index(:community_videos, [:shared_by_user_id])
    create index(:community_videos, [:video_id])
  end
end
