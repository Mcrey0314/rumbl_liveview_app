defmodule RumblLiveviewApp.Schema.CommunityVideo do
  use Ecto.Schema
  import Ecto.Changeset

  schema "community_videos" do
    belongs_to :video, RumblLiveviewApp.Schema.Video
    belongs_to :shared_by_user, RumblLiveviewApp.Schema.User

    timestamps()
  end

  def changeset(community_video, attrs) do
    community_video
    |> cast(attrs, [:video_id, :shared_by_user_id])
    |> validate_required([:video_id, :shared_by_user_id])
    |> foreign_key_constraint(:video_id)
    |> foreign_key_constraint(:shared_by_user_id)
    |> unique_constraint([:video_id])
  end
end
