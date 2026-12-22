defmodule Cinder.Integration.SnapshotTest do
  @moduledoc """
  A process rendering snapshots must put a finished table in its server-rendered HTML: the rows
  loaded, and nothing hidden while it waits on what the browser stored.
  """
  use Cinder.ConnCase, async: false
  import Phoenix.ConnTest, only: [get: 2, html_response: 2]
  import Phoenix.LiveViewTest, only: [live: 2, render: 1, render_hook: 3, element: 2]

  setup {Cinder.TestHelpers, :enable_async_loading}

  setup do
    artist = generate(artist(name: "Snapshot Artist"))
    generate(album(title: "Snapshot Album", genre: :rock, artist_id: artist.id))

    on_exit(fn ->
      Ash.bulk_destroy!(Music.Album, :destroy, %{})
      Ash.bulk_destroy!(Music.Artist, :destroy, %{})
    end)

    path =
      Cinder.TestLive.Fixture.register(fn assigns ->
        Cinder.Snapshot.put(true)

        ~H"""
        <Cinder.collection id="albums" resource={Music.Album} column_preferences?={true}>
          <:col :let={album} field="title" filter sort>{album.title}</:col>
          <:col :let={album} field="genre">{album.genre}</:col>
        </Cinder.collection>
        """
      end)

    %{path: path}
  end

  test "puts the rows in the server-rendered HTML", %{conn: conn, path: path} do
    assert conn |> get(path) |> html_response(200) =~ "Snapshot Album"
  end

  test "does not hide the table while waiting for stored column preferences", %{
    conn: conn,
    path: path
  } do
    html = conn |> get(path) |> html_response(200)

    [scroll] = Regex.run(~r/<div[^>]*id="albums-scroll"[^>]*>/, html)
    refute scroll =~ "invisible"
  end

  test "keeps the declared columns when the browser reports stored ones", %{
    conn: conn,
    path: path
  } do
    {:ok, view, _html} = live(conn, path)

    view
    |> element("#albums-column-prefs-hook")
    |> render_hook("apply_column_preferences", %{"hidden" => ["genre"], "order" => []})

    assert render(view) =~ "rock"
  end
end
