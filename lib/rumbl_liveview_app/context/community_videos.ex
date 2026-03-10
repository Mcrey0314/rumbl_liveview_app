defmodule RumblLiveviewApp.Context.CommunityVideos do
  import Ecto.Query, warn: false

  alias RumblLiveviewApp.Repo
  alias RumblLiveviewApp.Schema.CommunityVideo

  def list_community_videos do
    CommunityVideo
    |> preload([:video, :shared_by_user])
    |> Repo.all()
  end

  def list_videos_for_user(user_id) do
    CommunityVideo
    |> where([cv], cv.shared_by_user_id == ^user_id)
    |> preload([:video, :shared_by_user])
    |> Repo.all()
  end

  def share_community_video(attrs \\ %{}) do
    %CommunityVideo{}
    |> CommunityVideo.changeset(attrs)
    |> Repo.insert()
  end

  def update_community_video(%CommunityVideo{} = community_video, attrs) do
    community_video
    |> CommunityVideo.changeset(attrs)
    |> Repo.update()
  end

  def delete_community_video(%CommunityVideo{} = community_video) do
    Repo.delete(community_video)
  end
end
