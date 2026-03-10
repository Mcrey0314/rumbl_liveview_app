defmodule RumblLiveviewAppWeb.WatchModalComponent do
  use RumblLiveviewAppWeb, :html

  attr :selected_video, :map, required: true
  attr :annotations, :list, required: true
  attr :annotation_form, :any, required: true
  attr :allow_commenting, :boolean, default: false
  attr :current_user, :map, required: true
  attr :editing_annotation, :any, default: nil

  def watch_modal(assigns) do
    ~H"""
    <div class="fixed inset-0 z-50 flex items-center justify-center bg-black/50">
      <div class="bg-white rounded-lg shadow-xl w-full max-w-2xl p-6">

        <h3 class="text-lg font-semibold text-gray-900 mb-2">
          {@selected_video.title}
        </h3>

        <p class="text-sm text-gray-600 mb-2">
          Added By: {@selected_video.user.name}
        </p>

        <div class="w-full h-64 mb-4">
          <iframe
            class="w-full h-full rounded-md"
            src={"https://www.youtube.com/embed/#{extract_youtube_id(@selected_video.youtube_url)}"}
            allowfullscreen>
          </iframe>
        </div>

        <h3 class="text-md font-semibold text-gray-900 mb-2">
          URL
        </h3>
        <a href={@selected_video.youtube_url}
           class="text-blue-600 hover:text-blue-900 text-sm mb-2"
           target="_blank"
           rel="noopener noreferrer">
          Link
        </a>

        <h3 class="text-lg font-semibold text-gray-900 mb-2">
          Description
        </h3>
        <p class="text-sm text-gray-600 mb-2">
          {@selected_video.description}
        </p>

        <h3 class="text-lg font-semibold text-gray-900 mb-2">
          Annotations
        </h3>

        <div class="max-h-24 overflow-y-auto mb-4 space-y-2">
          <%= for annotation <- @annotations do %>
            <div class="border rounded-lg p-2 bg-white border-blue-600 border-2">
              <p class="text-sm font-semibold"><%= annotation.user.name %></p>
                <%= if @editing_annotation && @editing_annotation.id == annotation.id do %>
                  <!-- Edit Form -->
                  <.form for={@annotation_form} phx-submit="update_annotation">
                    <.input field={@annotation_form[:content]} type="textarea" label="Edit Comment" />

                    <div class="flex space-x-2 mt-2">
                      <button type="submit" class="px-4 py-2 bg-blue-600 rounded-md hover:bg-blue-700 text-white">Save</button>
                      <button phx-click="cancel_edit" class="px-4 py-2 rounded-md bg-gray-400 hover:bg-gray-500 text-white">Cancel</button>
                    </div>
                  </.form>
                <% else %>
                <!-- Normal Display -->
                <p class="text-sm text-gray-700"><%= annotation.content %></p>
                <p class="flex justify-start text-gray-700 text-xs">
                  <%= format_ph_time(annotation.inserted_at) %>
                </p>

                <%= if annotation.user.id == @current_user.id do %>
                  <div class="text-sm space-x-2">
                    <button
                      phx-click="edit_annotation"
                      phx-value-id={annotation.id}
                      class="text-indigo-600 hover:text-indigo-900 text-sm">
                      Edit
                    </button>

                    <button
                      phx-click="delete_annotation"
                      phx-value-id={annotation.id}
                      class="text-indigo-600 hover:text-indigo-900 text-sm">
                      Delete
                    </button>
                  </div>
                <% end %>
              <% end %>
            </div>
          <% end %>
        </div>

        <!-- Comment Form (Only if allowed) -->
        <%= if @allow_commenting do %>
          <.form for={@annotation_form} phx-submit="add_annotation">
            <.input
              field={@annotation_form[:content]}
              type="textarea"
              label="Add Comment"
              class="mt-2 mb-2 block w-full rounded-md bg-white px-3 py-1.5 text-base text-gray-900 outline-1 outline-offset-1 outline-gray-300 placeholder:text-gray-400 focus:outline-2 focus:-outline-offset-2 focus:outline-blue-400 sm:text-sm/6 dark:bg-white/5 dark:text-white dark:outline-white/10 dark:placeholder:text-gray-500 dark:focus:outline-blue-500"
            />

            <div class="flex justify-end space-x-3 mt-4">
              <button
                type="submit"
                class="px-4 py-2 rounded-md bg-blue-600 hover:bg-blue-700 text-white">
                Post Comment
              </button>

              <button
                phx-click="close_watch_modal"
                class="px-4 py-2 rounded-md bg-gray-400 hover:bg-gray-500 text-white">
                Close
              </button>
            </div>
          </.form>
        <% else %>
          <div class="flex justify-end space-x-3 mt-4">
            <button
              phx-click="close_watch_modal"
              class="px-4 py-2 rounded-md bg-blue-600 hover:bg-blue-700 text-white">
              Close
            </button>
          </div>
        <% end %>
        <!-- Close Button (ALWAYS visible) -->
      </div>
    </div>
    """
  end

  defp extract_youtube_id(url) do
    cond do
      String.contains?(url, "watch?v=") ->
        url |> String.split("watch?v=") |> List.last() |> String.split("&") |> List.first()

      String.contains?(url, "youtu.be/") ->
        url |> String.split("youtu.be/") |> List.last()

      true ->
        ""
    end
  end

  defp format_ph_time(nil), do: ""

  defp format_ph_time(%NaiveDateTime{} = ndt) do
    {:ok, dt} = DateTime.from_naive(ndt, "Etc/UTC")

    case DateTime.shift_zone(dt, "Asia/Manila") do
      {:ok, ph} ->
        Calendar.strftime(ph, "%I:%M %p")

      _ ->
        Calendar.strftime(dt, "%I:%M %p")
    end
  end

  defp format_ph_time(%DateTime{} = dt) do
    case DateTime.shift_zone(dt, "Asia/Manila") do
      {:ok, ph} ->
        Calendar.strftime(ph, "%I:%M %p")

      _ ->
        Calendar.strftime(dt, "%I:%M %p")
    end
  end

  defp format_ph_time(_), do: ""
end
