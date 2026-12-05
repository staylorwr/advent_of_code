defmodule Aoc.Year2026.Day03.FoggyForest do
  alias __MODULE__.Parser

  defmodule Parser do
    @doc "Returns a MapSet of {x, y} tree positions."
    def parse(input) do
      for {line, y} <- input |> String.split("\n", trim: true) |> Enum.with_index(),
          {"#", x} <- line |> String.graphemes() |> Enum.with_index(),
          into: MapSet.new(),
          do: {x, y}
    end
  end

  def part_1(input) do
    trees = Parser.parse(input)

    # Every square is found exactly once via its top edge: a pair of trees
    # in the same row, d apart, with trees directly d below each of them.
    trees
    |> Enum.group_by(fn {_x, y} -> y end, fn {x, _y} -> x end)
    |> Enum.flat_map(fn {y, xs} ->
      for x1 <- xs, x2 <- xs, x2 > x1, do: {x1, x2, y, x2 - x1}
    end)
    |> Enum.count(fn {x1, x2, y, d} ->
      MapSet.member?(trees, {x1, y + d}) and MapSet.member?(trees, {x2, y + d})
    end)
  end

  def part_2(input) do
    trees = Parser.parse(input)
    list = MapSet.to_list(trees)

    # Treat every pair of trees as a potential edge and look for the other two
    # corners on either side of it (the edge vector rotated by ±90°). Each square
    # has four edges, so it is found exactly four times.
    edge_hits =
      for {a, i} <- Enum.with_index(list),
          b <- Enum.drop(list, i + 1),
          side <- [1, -1],
          square_on_side?(trees, a, b, side),
          reduce: 0,
          do: (count -> count + 1)

    div(edge_hits, 4)
  end

  defp square_on_side?(trees, {ax, ay}, {bx, by}, side) do
    {rx, ry} = {-(by - ay) * side, (bx - ax) * side}
    MapSet.member?(trees, {ax + rx, ay + ry}) and MapSet.member?(trees, {bx + rx, by + ry})
  end
end
