defmodule RumblLiveviewApp.Schema.Annotation do
  use Ecto.Schema
  import Ecto.Changeset

  schema "annotations" do
    field :content, :string

    belongs_to :video, RumblLiveviewApp.Schema.Video
    belongs_to :user, RumblLiveviewApp.Schema.User

    timestamps()
  end

  def changeset(annotation, attrs) do
    annotation
    |> cast(attrs, [:content, :video_id, :user_id])
    |> validate_required([:content, :video_id, :user_id])
  end
end
