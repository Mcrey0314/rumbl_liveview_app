defmodule RumblLiveviewAppWeb.Pages.MyVideosLive do
  use RumblLiveviewAppWeb, :live_view

  alias RumblLiveviewAppWeb.NavComponent
  alias RumblLiveviewAppWeb.WatchModalComponent

  alias RumblLiveviewApp.Context.Videos
  alias RumblLiveviewApp.Context.CommunityVideos
  alias RumblLiveviewApp.Schema.Video

  alias RumblLiveviewApp.Context.Annotations
  alias RumblLiveviewApp.Schema.Annotation
  alias RumblLiveviewApp.Repo

  # Mount
  def mount(params, _session, socket) do
    user_id = String.to_integer(params["user_id"])

    user =
      RumblLiveviewApp.Context.Users.get_user(user_id)

    videos =
    Videos.list_videos_for_user(user.id)

    {:ok,
    assign(socket,
      current_user: user,
      user_id: user.id,
      videos: videos,
      community_videos: CommunityVideos.list_community_videos(),
      selected_video: nil,
      show_view_modal: false,
      show_watch_modal: false,
      show_edit_modal: false,
      show_delete_modal: false,
      show_share_modal: false,
      show_success_share_modal: false,
      annotations: [],
      annotation_form: to_form(Annotation.changeset(%Annotation{}, %{})),
      current_path: "/my_videos"
    )}
  end

  def handle_event("navigate", %{"path" => path}, socket) do
    {:noreply, push_navigate(socket, to: path)}
  end

  # Render
  def render(assigns) do
    ~H"""
    <div class="min-h-screen flex flex-col bg-gray-50">
      <.live_component
        module={NavComponent}
        id="nav"
        current_path={@current_path}
        current_user={@current_user}
        links={[
          {"Dashboard", "/dashboard?user_id=#{@current_user.id}"},
          {"My Videos", "/my_videos?user_id=#{@current_user.id}"},
          {"Add Video", "/add_video?user_id=#{@current_user.id}"},
          {"Community", "/community?user_id=#{@current_user.id}"}
        ]}
      />

      <h1 class="text-2xl font-bold text-black mb-5 mt-15 text-blue-500 text-center">
        My Videos
      </h1>

      <div class="flex justify-between items-center mb-4 py-12 px-4">
        <div>
          <h2 class="text-lg font-semibold text-black">Videos</h2>
          <p class="text-sm text-gray-600">
            A list of all the videos in your account.
          </p>
        </div>

        <a href={"/add_video?user_id=#{@current_user.id}"}
          class="bg-blue-600 text-white px-4 py-2 rounded-md hover:bg-blue-700">
          Add Video
        </a>
      </div>

      <div class="overflow-x-auto">
        <table class="min-w-full divide-y divide-gray-200 table-auto">

          <thead class="bg-gray-50">
            <tr>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                Title
              </th>

              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                Category
              </th>

              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                Added
              </th>

              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">
                Actions
              </th>
            </tr>
          </thead>

          <tbody class="bg-white divide-y divide-gray-200">

          <%= for video <- @videos do %>

            <tr class="hover:bg-gray-100">

              <td class="px-6 py-4 text-sm text-gray-900">
                <%= video.title %>
              </td>

              <td class="px-6 py-4 text-sm text-gray-500">
                <%= video.category %>
              </td>

              <td class="px-6 py-4 text-sm text-gray-500">
                <%= Calendar.strftime(video.inserted_at, "%m-%d-%Y") %>
              </td>

              <td class="px-6 py-4 text-sm space-x-3">

                <button phx-click="open_view_modal"
                        phx-value-id={video.id}
                        class="text-indigo-600 hover:text-indigo-900">
                  View
                </button>

                <button phx-click="open_watch_modal"
                        phx-value-id={video.id}
                        class="text-indigo-600 hover:text-indigo-900">
                  Watch
                </button>

                <button phx-click="open_edit_modal"
                        phx-value-id={video.id}
                        class="text-indigo-600 hover:text-indigo-900">
                  Edit
                </button>

                <button phx-click="open_delete_modal"
                        phx-value-id={video.id}
                        class="text-indigo-600 hover:text-indigo-900">
                  Delete
                </button>

                <%= unless Enum.any?(@community_videos, fn cv -> cv.video_id == video.id end) do %>
                  <button
                    phx-click="open_share_modal"
                    phx-value-id={video.id}
                    class="text-indigo-600 hover:text-indigo-900">
                    Share
                  </button>
                <% end %>
              </td>
            </tr>
          <% end %>
          </tbody>
        </table>
      </div>

      <%= if @show_view_modal do %>
        <.show_view_modal
          selected_video={@selected_video}/>
      <% end %>

      <%= if @show_watch_modal do %>
        <WatchModalComponent.watch_modal
          selected_video={@selected_video}
          annotations={@annotations}
          annotation_form={@annotation_form}
          allow_commenting={false}
        />
      <% end %>

      <%= if @show_edit_modal do %>
        <.show_edit_modal
          selected_video={@selected_video}/>
      <% end %>

      <%= if @show_delete_modal do %>
        <.show_delete_modal
          selected_video={@selected_video}/>
      <% end %>

      <%= if @show_share_modal do %>
        <.show_share_modal
          selected_video={@selected_video}
          current_user={@current_user}/>
      <% end %>

      <%= if @show_success_share_modal do %>
        <.show_success_share_modal/>
      <% end %>
    </div>
    """
  end

  def handle_event("logout", _, socket) do
    {:noreply, push_navigate(socket, to: "/")}
  end

  def handle_event("profile", _, socket) do
    {:noreply, push_navigate(socket, to: "/profile?user_id=#{socket.assigns.current_user.id}")}
  end

  def handle_event("open_watch_modal", %{"id" => id}, socket) do
    video =
      Videos.get_video!(id)
      |> Repo.preload(:user)

    annotations =
      Annotations.list_annotations_for_video(video.id)
      |> Repo.preload(:user)

    annotation_form =
      Annotation.changeset(%Annotation{}, %{})
      |> to_form()

    {:noreply,
      assign(socket,
        show_watch_modal: true,
        selected_video: video,
        annotations: annotations,
        annotation_form: annotation_form
      )}
  end

  def handle_event("open_view_modal", %{"id" => id}, socket) do
    video =
      RumblLiveviewApp.Context.Videos.get_video!(id)
      |> RumblLiveviewApp.Repo.preload(:user)

    {:noreply,
    assign(socket,
      show_view_modal: true,
      selected_video: video
    )}
  end

  def handle_event("open_edit_modal", %{"id" => id}, socket) do
    video =
      RumblLiveviewApp.Context.Videos.get_video!(id)
      |> RumblLiveviewApp.Repo.preload(:user)

      {:noreply,
        assign(
          socket,
          videos: Videos.list_videos_for_user(socket.assigns.user_id),
          show_edit_modal: true,
          selected_video: video
        )
      }
  end

  def handle_event("open_delete_modal", %{"id" => id}, socket) do
    video =
      Videos.get_video!(id)
      |> RumblLiveviewApp.Repo.preload(:user)

    {:noreply,
      assign(
        socket,
        videos: Videos.list_videos_for_user(socket.assigns.user_id),
        show_delete_modal: true,
        selected_video: video
      )
    }
  end

  def handle_event("open_share_modal", %{"id" => id}, socket) do
    video =
      Videos.get_video!(id)
      |> RumblLiveviewApp.Repo.preload(:user)

    {:noreply,
      assign(socket,
        selected_video: video,
        show_share_modal: true
      )
    }
  end

  def handle_event("close_view_modal", _, socket) do
    {:noreply, assign(socket, show_view_modal: false, selected_video: nil)}
  end

  def handle_event("close_watch_modal", _, socket) do
    {:noreply, assign(socket, show_watch_modal: false, selected_video: nil)}
  end

  def handle_event("close_edit_modal", _, socket) do
    {:noreply, assign(socket, show_edit_modal: false, selected_video: nil)}
  end

  def handle_event("close_delete_modal", _, socket) do
    {:noreply, assign(socket, show_delete_modal: false, selected_video: nil)}
  end

  def handle_event("close_success_share_modal", _, socket) do
    {:noreply, assign(socket,  show_success_share_modal: false, selected_video: nil)}
  end

  def handle_event("close_share_modal", _, socket) do
    {:noreply,
      assign(socket,
        show_share_modal: false,
        selected_video: nil
    )}
  end

  # UPDATE VIDEO
  def handle_event("update", %{"video" => params}, socket) do
    case Videos.update_video(socket.assigns.selected_video, params) do

      {:ok, video} ->

        {:noreply,
          socket
          |> assign(
            videos:
              Videos.list_videos_for_user(
                socket.assigns.current_user.id),
            selected_video: video,
            show_edit_modal: false
          )
          |> put_flash(:info, "Video updated successfully")
        }

      {:error, changeset} ->

        {:noreply,
          assign(socket, changeset: changeset)}
    end
  end

  # DELETE VIDEO
  def handle_event("delete", _, socket) do
    case Videos.delete_video(socket.assigns.selected_video) do

      {:ok, _video} ->

        {:noreply,
          socket
          |> assign(
            videos:
              Videos.list_videos_for_user(
                socket.assigns.current_user.id),
            selected_video: nil,
            show_delete_modal: false
          )
          |> put_flash(:info, "Video deleted successfully")
        }

      {:error, _} ->

        {:noreply,
          put_flash(socket, :error, "Delete failed")}
    end
  end

  # SHARE VIDEO
  def handle_event("share",
      %{"community_video" => params}, socket) do

    user_id = socket.assigns.current_user.id

    params =
      Map.put(params,
        "shared_by_user_id", user_id)

    case CommunityVideos.share_community_video(params) do

      {:ok, _} ->

        {:noreply,
          socket
          |> assign(show_share_modal: false)
          |> assign(show_success_share_modal: true)
          |> assign(community_videos: CommunityVideos.list_community_videos())
          |> put_flash(:info, "Video shared successfully!")
        }

      {:error, _} ->

        {:noreply,
          put_flash(socket,
            :error,
            "Failed to share video")}
    end
  end

  def handle_event("validate", %{"video" => params}, socket) do
    changeset =
      %Video{}
      |> Video.changeset(params)
      |> Map.put(:action, :validate)

      {:noreply, assign(socket, changeset: changeset)}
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

  def show_watch_modal(assigns) do
    ~H"""
    <div class="fixed inset-0 z-50 flex items-center justify-center bg-black/50">
      <div class="bg-white rounded-lg shadow-xl w-full max-w-2xl p-6">

        <!-- Video Title -->
        <h3 class="text-lg font-semibold text-gray-900 mb-2">
          {@selected_video.title}
        </h3>

        <!-- Added By -->
        <p class="text-sm text-gray-600 mb-2">
          Added By: {@selected_video.user.name}
        </p>

        <div class="w-full h-48 sm:h-64 md:h-80 lg:h-96 mb-4">
          <iframe
            class="w-full h-full rounded-md"
            src={"https://www.youtube.com/embed/#{extract_youtube_id(@selected_video.youtube_url)}"}
            frameborder="0"
            allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
            allowfullscreen>
          </iframe>
        </div>

        <!-- URL -->
        <h3 class="text-md font-semibold text-gray-900 mb-2">
          URL
        </h3>
        <a href={@selected_video.youtube_url}
          class="text-blue-600 hover:text-blue-900 text-sm mb-2"
          target="_blank"
          rel="noopener noreferrer">
          Link
        </a>

        <!-- Description -->
        <h3 class="text-lg font-semibold text-gray-900 mb-2">
          Description
        </h3>
        <p class="text-sm text-gray-600 mb-2">
          {@selected_video.description}
        </p>

        <!-- Description -->
        <h3 class="text-lg font-semibold text-gray-900 mb-2">
          Annotations
        </h3>
        <p class="text-sm text-gray-600 mb-2">
          Comments
        </p>

        <!-- Close Button -->
        <div class="flex justify-end space-x-3 mt-4">
          <button
            phx-click="close_watch_modal"
            class="px-4 py-2 rounded-md bg-blue-600 hover:bg-blue-700 text-white">
            Back to Videos
          </button>
        </div>
      </div>
    </div>
    """
  end

  def show_view_modal(assigns) do
    ~H"""
    <div class="fixed inset-0 z-50 flex items-center justify-center bg-black/50">
      <div class="bg-white rounded-lg shadow-xl w-full max-w-2xl p-6">

        <!-- Video Title -->
        <h3 class="text-lg font-semibold text-gray-900 mb-2">
          {@selected_video.title}
        </h3>

        <!-- Added By -->
        <p class="text-sm text-gray-600 mb-2">
          Added By: {@selected_video.user.name}
        </p>

        <!-- URL -->
        <h3 class="text-md font-semibold text-gray-900 mb-2">
          URL
        </h3>
        <a href={@selected_video.youtube_url}
          class="text-blue-600 hover:text-blue-900 text-sm mb-2"
          target="_blank"
          rel="noopener noreferrer">
          Link
        </a>

        <!-- Description -->
        <h3 class="text-lg font-semibold text-gray-900 mb-2">
          Description
        </h3>
        <p class="text-sm text-gray-600 mb-2">
          {@selected_video.description}
        </p>

        <!-- Close Button -->
        <div class="flex justify-end space-x-3 mt-4">
          <button
            phx-click="close_view_modal"
            class="px-4 py-2 rounded-md bg-blue-600 hover:bg-blue-700 text-white">
            Back to Videos
          </button>
        </div>
      </div>
    </div>
    """
  end

  def show_edit_modal(assigns) do
    ~H"""
    <div class="fixed inset-0 z-50 flex items-center justify-center bg-black/50">
      <div class="bg-white rounded-lg shadow-xl w-full max-w-2xl p-6">

        <form phx-submit="update">
          <%= if assigns[:flash] && Phoenix.Flash.get(assigns.flash, :info) do %>
            <div class="mb-4 px-4 py-2 rounded bg-green-100 text-green-800">
              <%= Phoenix.Flash.get(assigns.flash, :info) %>
            </div>
          <% end %>

          <input type="hidden"
                name="video[id]"
                value={@selected_video.id}/>

          <h3 class="text-lg font-semibold mb-2 text-black">Title</h3>

          <input
            name="video[title]"
            type="text"
            value={@selected_video.title}
            class="mt-2 mb-2 block w-full rounded-md bg-white px-3 py-1.5 text-base text-gray-900 outline-1 outline-offset-1 outline-gray-300 placeholder:text-gray-400 focus:outline-2 focus:-outline-offset-2 focus:outline-blue-600 sm:text-sm/6 dark:bg-white/5 dark:text-white dark:outline-white/10 dark:placeholder:text-gray-500 dark:focus:outline-blue-500"
          />

          <h3 class="text-lg font-semibold mb-2 text-black">
            YouTube URL
          </h3>

          <input
            name="video[youtube_url]"
            type="text"
            value={@selected_video.youtube_url}
            class="mt-2 mb-2 block w-full rounded-md bg-white px-3 py-1.5 text-base text-gray-900 outline-1 outline-offset-1 outline-gray-300 placeholder:text-gray-400 focus:outline-2 focus:-outline-offset-2 focus:outline-blue-600 sm:text-sm/6 dark:bg-white/5 dark:text-white dark:outline-white/10 dark:placeholder:text-gray-500 dark:focus:outline-blue-500"
          />

          <h3 class="text-lg font-semibold mb-2 text-black">
            Description
          </h3>

          <input
            name="video[description]"
            type="text"
            value={@selected_video.description}
            class="mt-2 mb-2 block w-full rounded-md bg-white px-3 py-1.5 text-base text-gray-900 outline-1 outline-offset-1 outline-gray-300 placeholder:text-gray-400 focus:outline-2 focus:-outline-offset-2 focus:outline-blue-600 sm:text-sm/6 dark:bg-white/5 dark:text-white dark:outline-white/10 dark:placeholder:text-gray-500 dark:focus:outline-blue-500"
          />

          <h3 class="text-lg font-semibold mb-2 text-black">
            Category
          </h3>

          <select
            name="video[category]"
            required
            class="mt-2 mb-2 block w-full rounded-md bg-white px-3 py-1.5 text-base text-gray-900 outline-1 outline-offset-1 outline-gray-300 placeholder:text-gray-400 focus:outline-2 focus:-outline-offset-2 focus:outline-blue-600 sm:text-sm/6 dark:bg-white/5 dark:text-white dark:outline-white/10 dark:placeholder:text-gray-500 dark:focus:outline-blue-500"
          >

            <option value="Action"
              selected={@selected_video.category=="Action"}>
              Action
            </option>

            <option value="Comedy"
              selected={@selected_video.category=="Comedy"}>
              Comedy
            </option>

            <option value="Drama"
              selected={@selected_video.category=="Drama"}>
              Drama
            </option>

            <option value="Educational"
              selected={@selected_video.category=="Educational"}>
              Educational
            </option>

            <option value="Music"
              selected={@selected_video.category=="Music"}>
              Music
            </option>

            <option value="Romance"
              selected={@selected_video.category=="Romance"}>
              Romance
            </option>

            <option value="Sci-Fi"
              selected={@selected_video.category=="Sci-Fi"}>
              Sci-Fi
            </option>

          </select>

          <div class="flex justify-end space-x-3 mt-4">

            <button
              phx-click="close_edit_modal"
              type="button"
              class="px-4 py-2 bg-gray-400 hover:bg-gray-500 text-white rounded">
              Cancel
            </button>

            <button
              type="submit"
              class="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white rounded">
              Save Changes
            </button>
          </div>
        </form>
      </div>
    </div>
    """
  end

  def show_delete_modal(assigns) do
    ~H"""
    <div class="fixed inset-0 z-50 flex items-center justify-center bg-black/50">
      <div class="bg-white rounded-lg shadow-xl w-full max-w-md p-6">

        <p class="text-sm text-gray-600 mb-4">
          Are you sure you want to delete this video?
        </p>

        <div class="flex justify-end space-x-3">
          <button
            phx-click="close_delete_modal"
            class="px-4 py-2 rounded-md bg-gray-400 hover:bg-gray-600 text-white">
            Cancel
          </button>

          <form phx-submit="delete">
            <button
              type="submit"
              class="px-4 py-2 rounded-md bg-red-600 hover:bg-red-700 text-white">
              Delete
            </button>
          </form>
        </div>
      </div>
    </div>
    """
  end

  def show_share_modal(assigns) do
    ~H"""
    <div class="fixed inset-0 z-50 flex items-center justify-center bg-black/50">
      <div class="bg-white rounded-lg shadow-xl w-full max-w-md p-6">

        <p class="text-sm text-gray-600 mb-4">
            Share "<%= @selected_video.title %>" to community?
        </p>

        <div class="flex justify-end space-x-3">
          <button
            phx-click="close_share_modal"
            class="px-4 py-2 rounded-md bg-gray-400 hover:bg-gray-600 text-white">
            Cancel
          </button>

          <form phx-submit="share">
            <input
              name="community_video[video_id]"
              type="hidden"
              value={@selected_video.id}
            />

            <button
              type="submit"
              class="px-4 py-2 rounded-md bg-blue-600 hover:bg-blue-700 text-white">
              Share
            </button>
          </form>

        </div>
      </div>
    </div>
    """
  end

  def show_success_share_modal(assigns) do
    ~H"""
      <div class="fixed inset-0 z-50 flex items-center justify-center bg-black/50">
        <div class="bg-white rounded-lg shadow-xl w-full max-w-lg p-6">
            <h1 class="text-lg text-blue-600 text-center m-2 font-semibold">Shared Video</h1>
            <div class="mb-4 px-4 py-2 flex flex-col items-center justify-center">
              <svg xmlns="http://www.w3.org/2000/svg"
                  fill="none" viewBox="0 0 24 24"
                  stroke-width="1.5"
                  stroke="currentColor"
                  class="size-10 text-emerald-600 mt-4 mb-2">
                <path stroke-linecap="round" stroke-linejoin="round"
                      d="M9 12.75 11.25 15 15 9.75M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z" />
              </svg>
              <span class="text-md font-semibold text-black">
                Successfully, Shared Videos in Community
              </span>
              <p><%= @flash["info"] %></p>
            </div>

            <div class="mt-4 flex justify-end gap-2">
              <button class="mt-6 w-full rounded-md bg-blue-600 px-3 py-1.5 text-white hover:bg-blue-500"
                phx-click="close_success_share_modal"
                type="button"
              >
                Back to My Videos
              </button>
            </div>
        </div>
      </div>
    """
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
end
