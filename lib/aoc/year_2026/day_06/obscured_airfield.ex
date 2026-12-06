defmodule Aoc.Year2026.Day06.ObscuredAirfield do
  alias __MODULE__.Parser

  defmodule Parser do
    @doc """
    Parses the manual into an undirected adjacency map.

        iex> parse("7-8\\n5-7,6\\n")
        %{5 => MapSet.new([6, 7]), 6 => MapSet.new([5]), 7 => MapSet.new([5, 8]), 8 => MapSet.new([7])}
    """
    def parse(input) do
      input
      |> String.split("\n", trim: true)
      |> Enum.flat_map(fn line ->
        [light, rest] = String.split(line, "-")
        light = String.to_integer(light)
        for other <- String.split(rest, ","), do: {light, String.to_integer(other)}
      end)
      |> Enum.reduce(%{}, fn {a, b}, graph ->
        graph
        |> Map.update(a, MapSet.new([b]), &MapSet.put(&1, b))
        |> Map.update(b, MapSet.new([a]), &MapSet.put(&1, a))
      end)
    end
  end

  def part_1(input) do
    input
    |> Parser.parse()
    |> middle()
  end

  @doc """
  The light in the middle of an odd-sized square grid, found by peeling off the
  outer ring (every light with fewer than four remaining neighbours) until one
  light is left.
  """
  def middle(graph) when map_size(graph) == 1, do: graph |> Map.keys() |> hd()

  def middle(graph) do
    ring =
      for {light, neighbours} <- graph, MapSet.size(neighbours) < 4, into: MapSet.new(), do: light

    graph
    |> Map.drop(MapSet.to_list(ring))
    |> Map.new(fn {light, neighbours} -> {light, MapSet.difference(neighbours, ring)} end)
    |> middle()
  end

  @anchors %{1 => {47, 30}, 2 => {29, 59}, 3 => {56, 35}}

  def part_2(input, anchors \\ @anchors, target \\ 2026) do
    {x, y} =
      input
      |> Parser.parse()
      |> layout()
      |> orient(anchors)
      |> Map.fetch!(target)

    "#{x},#{y}"
  end

  @doc """
  Assigns grid coordinates to every light in some orientation. With one corner
  at `{0, 0}` and an adjacent corner at `{last, 0}`, a light at `{x, y}` is
  `x + y` hops from the first and `last - x + y` from the second, which solve
  for `x` and `y`.
  """
  def layout(graph) do
    [origin | _] = corners = for {light, ns} <- graph, MapSet.size(ns) == 2, do: light
    last = round(:math.sqrt(map_size(graph))) - 1
    from_origin = distances(graph, origin)
    from_edge = distances(graph, Enum.find(corners, &(from_origin[&1] == last)))

    Map.new(graph, fn {light, _} ->
      x = div(from_origin[light] - from_edge[light] + last, 2)
      {light, {x, from_origin[light] - x}}
    end)
  end

  # The 8 rotations/reflections of the plane, applied before translating.
  @symmetries for {sx, sy} <- [{1, 1}, {1, -1}, {-1, 1}, {-1, -1}],
                  swap <- [false, true],
                  do: {sx, sy, swap}

  @doc """
  Rotates/flips and translates the layout so every anchor light lands on its
  required coordinates.
  """
  def orient(coords, anchors) do
    [{ref, {rx, ry}} | _] = Enum.to_list(anchors)

    Enum.find_value(@symmetries, fn sym ->
      {tx, ty} = transform(coords[ref], sym)
      shift = {rx - tx, ry - ty}
      placed = Map.new(coords, fn {light, p} -> {light, place(p, sym, shift)} end)
      if Enum.all?(anchors, fn {light, q} -> placed[light] == q end), do: placed
    end)
  end

  defp transform({x, y}, {sx, sy, false}), do: {sx * x, sy * y}
  defp transform({x, y}, {sx, sy, true}), do: {sx * y, sy * x}

  defp place(p, sym, {dx, dy}) do
    {x, y} = transform(p, sym)
    {x + dx, y + dy}
  end

  defp distances(graph, start), do: bfs(graph, [start], %{start => 0})

  defp bfs(_graph, [], dist), do: dist

  defp bfs(graph, frontier, dist) do
    {next, dist} =
      for light <- frontier, n <- graph[light], reduce: {[], dist} do
        {next, dist} when is_map_key(dist, n) -> {next, dist}
        {next, dist} -> {[n | next], Map.put(dist, n, dist[light] + 1)}
      end

    bfs(graph, next, dist)
  end
end
