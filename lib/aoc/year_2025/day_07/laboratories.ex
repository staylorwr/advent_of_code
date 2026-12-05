defmodule Aoc.Year2025.Day07.Laboratories do
  alias __MODULE__.Parser

  defmodule Parser do
    @doc "Returns {start_column, rows}, where each row is a MapSet of splitter columns."
    def parse(input) do
      [first | rest] = String.split(input, "\n", trim: true)
      {start, 1} = :binary.match(first, "S")

      rows =
        Enum.map(rest, fn line ->
          for {?^, x} <- line |> String.to_charlist() |> Enum.with_index(),
              into: MapSet.new(),
              do: x
        end)

      {start, rows}
    end
  end

  def part_1(input) do
    input
    |> Parser.parse()
    |> run()
    |> elem(1)
  end

  def part_2(input) do
    input
    |> Parser.parse()
    |> run()
    |> elem(0)
    |> Map.values()
    |> Enum.sum()
  end

  # Walks down the manifold tracking how many timelines reach each column.
  # Returns {timelines_by_column, splitters_hit}. Part 1 only cares which
  # columns are lit (one split per splitter reached, however many timelines);
  # part 2 sums the timeline counts that exit the bottom.
  defp run({start, rows}) do
    Enum.reduce(rows, {%{start => 1}, 0}, fn splitters, {beams, splits} ->
      {hit, passing} = Map.split(beams, MapSet.to_list(splitters))

      beams =
        for {x, n} <- hit, dx <- [-1, 1], reduce: passing do
          acc -> Map.update(acc, x + dx, n, &(&1 + n))
        end

      {beams, splits + map_size(hit)}
    end)
  end
end
