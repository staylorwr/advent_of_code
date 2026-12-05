defmodule Aoc.Year2026.Day02.FulminatingFarmland do
  alias __MODULE__.Parser

  @colors ~w(r o y g b v)
  @cycle length(@colors)

  defmodule Parser do
    def parse(input) do
      input
      |> String.trim()
      |> String.graphemes()
    end
  end

  def part_1(input) do
    input
    |> Parser.parse()
    |> Enum.map(&color_index/1)
    |> Enum.reduce({0, 0}, fn target, {position, distance} ->
      {target, distance + steps(position, target)}
    end)
    |> elem(1)
  end

  def part_2(input) do
    counts =
      input
      |> Parser.parse()
      |> Enum.map(&color_index/1)
      |> Enum.frequencies()

    greedy_walk(0, counts, 0)
  end

  defp greedy_walk(_position, counts, distance) when map_size(counts) == 0, do: distance

  defp greedy_walk(position, counts, distance) do
    target = Enum.max_by(Map.keys(counts), &steps(position, &1))
    greedy_walk(target, take_one(counts, target), distance + steps(position, target))
  end

  defp take_one(counts, color) do
    case counts do
      %{^color => 1} -> Map.delete(counts, color)
      _ -> Map.update!(counts, color, &(&1 - 1))
    end
  end

  defp color_index(color), do: Enum.find_index(@colors, &(&1 == color))

  # Always moves at least 1; landing on the same color is a full lap.
  defp steps(from, to), do: Integer.mod(to - from - 1, @cycle) + 1
end
