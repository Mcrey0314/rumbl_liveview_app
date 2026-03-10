defmodule RumblLiveviewApp.Context.Annotations do
  import Ecto.Query, warn: false
  alias RumblLiveviewApp.Repo
  alias RumblLiveviewApp.Schema.Annotation

  def list_annotations_for_video(video_id) do
    from(a in Annotation,
      where: a.video_id == ^video_id,
      order_by: [asc: a.inserted_at],
      preload: [:user]
    )
    |> Repo.all()
  end

  def create_annotation(attrs \\ %{}) do
    %Annotation{}
    |> Annotation.changeset(attrs)
    |> Repo.insert()
  end

  def get_annotation!(id) do
    Repo.get!(Annotation, id)
  end

  def update_annotation(%Annotation{} = annotation, attrs) do
    annotation
    |> Annotation.changeset(attrs)
    |> Repo.update()
  end

  def delete_annotation(%Annotation{} = annotation) do
    Repo.delete(annotation)
  end
end
