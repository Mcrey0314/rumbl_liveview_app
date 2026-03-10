defmodule RumblLiveviewApp.Context.Videos do
  import Ecto.Query, warn: false

  alias RumblLiveviewApp.Repo
  alias RumblLiveviewApp.Schema.Video

  def list_videos_for_user(user_id) do
    Repo.all(from v in Video, where: v.user_id == ^user_id)
  end

  def get_video!(id) do
    RumblLiveviewApp.Schema.Video
    |> RumblLiveviewApp.Repo.get!(id)
    |> RumblLiveviewApp.Repo.preload(:user)
  end

  def create_video(attrs \\ %{}) do
    %Video{}
    |> Video.changeset(attrs)
    |> Repo.insert()
  end

  def update_video(%Video{} = video, attrs) do
    video
    |> Video.changeset(attrs)
    |> Repo.update()
  end

  def delete_video(%Video{} = video) do
    Repo.delete(video)
  end
end
