defmodule RumblLiveviewAppWeb.Pages.CommunityLive do
  use RumblLiveviewAppWeb, :live_view

  alias RumblLiveviewAppWeb.WatchModalComponent
  alias RumblLiveviewAppWeb.NavComponent
  alias RumblLiveviewApp.Schema.Annotation
  alias RumblLiveviewApp.Context.CommunityVideos
  alias RumblLiveviewApp.Context.Annotations
  alias RumblLiveviewApp.Repo

  # mount
  def mount(params, _session, socket) do
    user_id = String.to_integer(params["user_id"])

    user =
      RumblLiveviewApp.Context.Users.get_user(user_id)

    videos =
      CommunityVideos.list_videos_for_user(user.id)

    {:ok,
    assign(socket,
      current_user: user,
      user_id: user.id,
      videos: videos,
      selected_video: nil,
      community_videos:
        CommunityVideos.list_community_videos()
        |> RumblLiveviewApp.Repo.preload([:video, :shared_by_user]),
      show_watch_modal: false,
      current_path: "/community",
      annotations: [],
      annotation_form: to_form(Annotation.changeset(%Annotation{}, %{})),
      editing_annotations: nil
    )}
  end

  # events
  def handle_event("logout", _, socket) do
    {:noreply, push_navigate(socket, to: "/")}
  end

  def handle_event("profile", _, socket) do
    {:noreply, push_navigate(socket, to: "/profile?user_id=#{socket.assigns.current_user.id}")}
  end

  def handle_event("navigate", %{"path" => path}, socket) do
    {:noreply, push_navigate(socket, to: path)}
  end

  def handle_event("open_watch_modal", %{"id" => id}, socket) do
    video =
      RumblLiveviewApp.Context.Videos.get_video!(id)
      |> RumblLiveviewApp.Repo.preload(:user)

    annotations =
      Annotations.list_annotations_for_video(video.id)
      |> RumblLiveviewApp.Repo.preload(:user)

    annotation_form =
      Annotation.changeset(%Annotation{}, %{})
      |> to_form()

      {:noreply,
        assign(socket,
          show_watch_modal: true,
          selected_video: video,
          annotations: annotations,
          annotation_form: annotation_form,
          editing_annotation: nil
      )}
  end

  def handle_event("close_watch_modal", _, socket) do
    {:noreply,
    socket
    |> assign(:show_watch_modal, false)
    |> assign(:selected_video, nil)}
  end

  def handle_event("add_annotation", %{"annotation" => params}, socket) do
    video = socket.assigns.selected_video
    user = socket.assigns.current_user

    params =
      params
      |> Map.put("video_id", video.id)
      |> Map.put("user_id", user.id)

    case Annotations.create_annotation(params) do
      {:ok, _annotation} ->
        annotations =
          Annotations.list_annotations_for_video(video.id)
          |> RumblLiveviewApp.Repo.preload(:user)

        {:noreply,
          socket
          |> assign(:annotations, annotations)
          |> assign(:annotation_form, to_form(Annotation.changeset(%Annotation{}, %{})))
        }

      {:error, changeset} ->
        {:noreply,
          assign(socket, :annotation_form, to_form(changeset))
        }
    end
  end

  def handle_event("edit_annotation", %{"id" => id}, socket) do
    annotation = Annotations.get_annotation!(id)

    if annotation.user_id == socket.assigns.current_user.id do
      form = Annotation.changeset(annotation, %{}) |> to_form()

      {:noreply,
      socket
      |> assign(:annotation_form, form)
      |> assign(:editing_annotation, annotation)}
    else
        {:noreply, put_flash(socket, :error, "Not authorized")}
    end
  end

  def handle_event("update_annotation", %{"annotation" => params}, socket) do
    annotation = socket.assigns.editing_annotation
      case Annotations.update_annotation(annotation, params) do
      {:ok, _updated} ->
        annotations =
          Annotations.list_annotations_for_video(socket.assigns.selected_video.id)
          |> Repo.preload(:user)

        {:noreply,
        socket
        |> assign(:annotations, annotations)
        |> assign(:annotation_form, to_form(Annotation.changeset(%Annotation{}, %{})))
        |> assign(:editing_annotation, nil)}

      {:error, changeset} ->
        {:noreply, assign(socket, :annotation_form, to_form(changeset))}
    end
  end

  def handle_event("delete_annotation", %{"id" => id}, socket) do
    annotation = Annotations.get_annotation!(id)

    if annotation.user_id == socket.assigns.current_user.id do
      {:ok, _deleted} = Annotations.delete_annotation(annotation)

      annotations =
        Annotations.list_annotations_for_video(socket.assigns.selected_video.id)

      {:noreply,
      socket
      |> assign(:annotations, annotations)}
    else
      {:noreply, put_flash(socket, :error, "Not authorized")}
    end
  end

  def handle_event("cancel_edit", _, socket) do
    {:noreply, assign(socket, :editing_annotation, nil)}
  end

  defp extract_youtube_id(url) do
    cond do
      String.contains?(url, "watch?v=") ->
        url
        |> String.split("watch?v=")
        |> List.last()
        |> String.split("&")
        |> List.first()

      String.contains?(url, "youtu.be/") ->
        url
        |> String.split("youtu.be/")
        |> List.last()

      true ->
        ""
    end
  end

  # render
  def render(assigns) do
    ~H"""
      <div class="min-h-screen flex flex-col bg-gray-50">

        <.live_component
          module={NavComponent}
          id="nav"
          current_user={@current_user}
          current_path={@current_path}
          links={[
            {"Dashboard", "/dashboard?user_id=#{@current_user.id}"},
            {"My Videos", "/my_videos?user_id=#{@current_user.id}"},
            {"Add Video", "/add_video?user_id=#{@current_user.id}"},
            {"Community", "/community?user_id=#{@current_user.id}"}
          ]}
        />

        <%= if @show_watch_modal do %>
          <WatchModalComponent.watch_modal
            selected_video={@selected_video}
            annotations={@annotations}
            annotation_form={@annotation_form}
            allow_commenting={true}
            current_user={@current_user}
            editing_annotation={@editing_annotation}
          />
        <% end %>

        <h1 class="text-2xl font-bold text-black mb-5 mt-15 text-blue-500 text-center">
            Community
        </h1>

        <div class="max-h-[600px] overflow-y-auto sm:mx-auto sm:w-full sm:max-w-5xl shadow-lg rounded-lg p-4">
          <%= for community_video <- @community_videos do %>
            <%= if community_video.shared_by_user_id != @current_user.id do %>
                <div class="flex flex-col sm:flex-row items-start sm:items-center mb-4">
                  <!-- Video -->
                  <div class="w-full sm:w-1/2">
                    <iframe
                      class="w-full h-64 sm:h-full rounded-l-lg px-4"
                      src={"https://www.youtube.com/embed/#{extract_youtube_id(community_video.video.youtube_url)}"}
                      title="Community Video"
                      frameborder="0"
                      allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                      allowfullscreen>
                    </iframe>
                  </div>

                  <!-- Card -->
                  <div class="card w-full sm:w-1/2 max-w-md transition duration-300 ease-in-out mb-2">

                    <div class="card-body">

                      <h5 class="card-title mb-2.5">
                        <%= community_video.video.title %>
                      </h5>

                      <h2 class="card-title mb-2.5 text-sm text-gray-500">
                        Shared by <%= community_video.shared_by_user.name %>
                      </h2>

                      <p class="mb-4 text-justify text-black">
                        <%= community_video.video.description %>
                      </p>

                      <div class="text-right">
                        <button
                        phx-click="open_watch_modal"
                        phx-value-id={community_video.video_id}
                        class="bg-blue-600 text-white px-10 py-2 rounded-md hover:bg-blue-700">
                          Watch
                        </button>
                      </div>
                    </div>
                  </div>
                </div>
                <hr class="border-t border-gray-300 my-2">
            <% end %>
            <% end %>
          </div>
        </div>
    """
  end
end
