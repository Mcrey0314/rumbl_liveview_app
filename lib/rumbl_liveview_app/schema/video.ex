defmodule RumblLiveviewApp.Schema.Video do
  use Ecto.Schema
  import Ecto.Changeset

  schema "videos" do
    field :title, :string
    field :youtube_url, :string
    field :description, :string
    field :category, :string

    belongs_to :user, RumblLiveviewApp.Schema.User

    timestamps()
  end

  @categories ["Action", "Comedy", "Documentary", "Drama", "Educational", "Music", "Romance", "Sci-Fi"]

  def categories, do: @categories

  def changeset(video, attrs) do
    video
    |> cast(attrs, [:title, :youtube_url, :description, :category, :user_id])
    |> validate_required([:title, :youtube_url, :category, :user_id],
        message: "This field cannot be empty"
      )
    |> validate_format(
      :youtube_url,
      ~r/^https?:\/\/(www\.)?(youtube\.com\/watch\?v=|youtu\.be\/)\S+$/,
      message: "must be a valid YouTube URL"
    )
  end
end
