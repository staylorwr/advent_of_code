defmodule Aoc.Year2026.Day01.DustyShed do
  alias __MODULE__.Parser

  defmodule Parser do
    def parse(input) do
      input
      |> String.split("\n", trim: true)
      |> Enum.map(&String.to_integer/1)
    end
  end

  def part_1(input) do
    input
    |> Parser.parse()
    |> product_of_three_by_frequency(:desc)
  end

  def part_2(input) do
    input
    |> Parser.parse()
    |> product_of_three_by_frequency(:asc)
  end

  defp product_of_three_by_frequency(ids, direction) do
    ids
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_id, count} -> count end, direction)
    |> Enum.take(3)
    |> Enum.map(fn {id, _count} -> id end)
    |> Enum.product()
  end
end
