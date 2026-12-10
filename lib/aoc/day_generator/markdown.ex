defmodule Aoc.DayGenerator.Markdown do
  @moduledoc """
  Converts the puzzle articles of an Advent of Code page into markdown.

  Paragraphs and list items are wrapped, `<pre>` blocks become fenced code
  blocks with their text kept exactly, and relative links point at the site.
  """

  @site "https://adventofcode.com"

  @doc """
  Renders every puzzle article (`article.day-desc`) in the page.

      iex> from_html(~s(<article class="day-desc"><h2>--- Day 1: X ---</h2><p>Hi <em>there</em>.</p></article>))
      "## --- Day 1: X ---\\n\\nHi *there*."
  """
  def from_html(html) do
    html
    |> Floki.parse_document!()
    |> Floki.find("article.day-desc")
    |> from_articles()
  end

  @doc """
  Renders already-parsed article nodes, wrapping prose to `width` columns.
  """
  def from_articles(articles, width \\ 78) do
    articles
    |> Enum.flat_map(fn {_, _, children} -> children end)
    |> Enum.map(&block(&1, width))
    |> Enum.reject(&(&1 == ""))
    |> Enum.join("\n\n")
  end

  defp block({"h2", _, kids}, _width), do: "## " <> String.trim(inline(kids))

  defp block({"pre", _, kids}, _width) do
    "```\n" <> String.trim_trailing(Floki.text(kids), "\n") <> "\n```"
  end

  defp block({"ul", _, kids}, width) do
    kids |> items() |> Enum.map_join("\n", &list_item("- ", &1, width))
  end

  defp block({"ol", _, kids}, width) do
    kids
    |> items()
    |> Enum.with_index(1)
    |> Enum.map_join("\n", fn {item, i} -> list_item("#{i}. ", item, width) end)
  end

  defp block({"p", _, kids}, width), do: wrap(inline(kids), width)
  defp block(node, width), do: wrap(inline([node]), width)

  defp items(kids), do: for({"li", _, item} <- kids, do: item)

  defp list_item(marker, kids, width) do
    indent = String.duplicate(" ", String.length(marker))
    lines = kids |> inline() |> wrap(width - String.length(marker))
    marker <> String.replace(lines, "\n", "\n" <> indent)
  end

  defp inline(nodes) when is_list(nodes), do: Enum.map_join(nodes, &inline/1)
  defp inline(text) when is_binary(text), do: text
  defp inline({:comment, _}), do: ""

  # An emphasised answer like <code><em>28</em></code>.
  defp inline({"code", _, [{"em", _, kids}]}), do: "*`#{Floki.text(kids)}`*"
  defp inline({"code", _, kids}), do: "`#{Floki.text(kids)}`"
  defp inline({"em", _, kids}), do: "*#{inline(kids)}*"

  defp inline({"a", attrs, kids}) do
    case List.keyfind(attrs, "href", 0) do
      {_, "/" <> _ = path} -> "[#{inline(kids)}](#{@site}#{path})"
      {_, href} -> "[#{inline(kids)}](#{href})"
      nil -> inline(kids)
    end
  end

  defp inline({_, _, kids}), do: inline(kids)

  defp wrap(text, width) do
    if String.trim(text) == "", do: "", else: Aoc.WordWrap.paragraph(text, width)
  end
end
