defmodule Cinder.Snapshot do
  @moduledoc """
  Renders the calling process's collections as snapshots, for a page nobody operates — a
  documentation preview, a printout — that must look finished in its server-rendered HTML: the
  first page is loaded before the render, and the columns, filters and state are drawn as declared
  instead of waiting for what the browser stored.

  Process-scoped, like `Gettext.put_locale/1`, because the page that wants a snapshot is rarely the
  code that renders its tables: call `put/1` in the LiveView's `mount/3`, which runs in the process
  of both the disconnected render and the connected one.
  """

  @key :cinder_snapshot

  @doc "Turns snapshot rendering on or off for the calling process."
  @spec put(boolean()) :: boolean() | nil
  def put(on?) when is_boolean(on?), do: Process.put(@key, on?)

  @doc "Whether the calling process renders its collections as snapshots."
  @spec on?() :: boolean()
  def on?, do: Process.get(@key, false)
end
