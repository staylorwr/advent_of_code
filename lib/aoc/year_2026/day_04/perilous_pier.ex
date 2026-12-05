defmodule Aoc.Year2026.Day04.PerilousPier do
  alias __MODULE__.Parser

  defmodule Parser do
    def parse(input), do: String.split(input, "\n", trim: true)
  end

  def part_1(input) do
    input
    |> Parser.parse()
    |> Enum.map(&shortest_period/1)
    |> Enum.sum()
  end

  def part_2(input) do
    input
    |> Parser.parse()
    |> Enum.join()
    |> shortest_period()
  end

  @doc """
  The fewest instructions whose repetition reproduces every known color.

      iex> shortest_period("o??v???y")
      5
  """
  def shortest_period(barcode) do
    size = byte_size(barcode)

    known =
      for <<color <- barcode>>, reduce: {[], 0} do
        {acc, i} when color == ?? -> {acc, i + 1}
        {acc, i} -> {[{color, i} | acc], i + 1}
      end
      |> elem(0)
      |> Enum.reverse()

    Enum.find(1..max(size, 1), fn period ->
      not neighbour_conflict?(barcode, size, period, 0) and fits_period?(known, period)
    end)
  end

  # Cheap filter: two known colors exactly `period` apart that differ rule the
  # period out. Most bad periods fail here within a handful of byte reads.
  defp neighbour_conflict?(_barcode, size, period, i) when i + period >= size, do: false

  defp neighbour_conflict?(barcode, size, period, i) do
    a = :binary.at(barcode, i)
    b = :binary.at(barcode, i + period)

    if a != ?? and b != ?? and a != b,
      do: true,
      else: neighbour_conflict?(barcode, size, period, i + 1)
  end

  # Full check: every known color in a slot (positions congruent mod `period`)
  # must agree, even when `?`s separate them.
  defp fits_period?(known, period) do
    Enum.reduce_while(known, %{}, fn {color, i}, slots ->
      slot = rem(i, period)

      case slots do
        %{^slot => ^color} -> {:cont, slots}
        %{^slot => _other} -> {:halt, :conflict}
        _ -> {:cont, Map.put(slots, slot, color)}
      end
    end) != :conflict
  end
end
