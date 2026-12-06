defmodule Aoc.Year2026.Day05.RhythmicFactory do
  alias __MODULE__.Parser

  defmodule Parser do
    @doc """
    Parses the button row into button terms.

        iex> parse("[oct] [*7] [4] [0->3] [/3] [bksp]")
        [:oct, {:mul, 7}, {:append, 4}, {:replace, "0", "3"}, {:div, 3}, :bksp]
    """
    def parse(input) do
      ~r/\[([^\]]+)\]/
      |> Regex.scan(input, capture: :all_but_first)
      |> Enum.map(fn [label] -> button(label) end)
    end

    defp button("oct"), do: :oct
    defp button("bksp"), do: :bksp
    defp button("*" <> n), do: {:mul, String.to_integer(n)}
    defp button("/" <> n), do: {:div, String.to_integer(n)}

    defp button(label) do
      case String.split(label, "->") do
        [from, to] -> {:replace, from, to}
        [n] -> {:append, String.to_integer(n)}
      end
    end
  end

  def part_1(input) do
    input
    |> Parser.parse()
    |> reachable(3)
    |> Enum.sum()
  end

  def part_2(input) do
    input
    |> Parser.parse()
    |> reachable(:infinity, 9999)
    |> Enum.sum()
  end

  @doc """
  Every value reachable from 0 in at most `presses` button presses (or any
  number, given `:infinity`). A press that would push the display above `max`
  does nothing. (Integers sort below atoms, so `max: :infinity` never caps.)
  """
  def reachable(buttons, presses, max \\ :infinity) do
    explore(buttons, presses, max, MapSet.new([0]), MapSet.new([0]))
  end

  defp explore(buttons, presses, max, seen, frontier) do
    if presses == 0 or Enum.empty?(frontier) do
      seen
    else
      next =
        for value <- frontier,
            button <- buttons,
            result = press(value, button),
            result <= max,
            into: MapSet.new(),
            do: result

      new = MapSet.difference(next, seen)
      explore(buttons, countdown(presses), max, MapSet.union(seen, new), new)
    end
  end

  defp countdown(:infinity), do: :infinity
  defp countdown(n), do: n - 1

  @doc """
  Applies one button press to the displayed value.

      iex> press(0, {:append, 3})
      3
      iex> press(3, {:append, 3})
      33
      iex> press(123, {:mul, 11})
      1353
      iex> press(118, {:div, 7})
      16
      iex> press(101, {:replace, "1", "8"})
      808
      iex> press(0, {:replace, "0", "8"})
      8
      iex> press(123, :oct)
      173
      iex> press(26, :bksp)
      2
      iex> press(2, :bksp)
      0
  """
  def press(0, {:append, n}), do: n
  def press(value, {:append, n}), do: String.to_integer("#{value}#{n}")
  def press(value, {:mul, n}), do: value * n
  def press(value, {:div, n}), do: div(value, n)

  def press(value, {:replace, from, to}),
    do: value |> Integer.to_string() |> String.replace(from, to) |> String.to_integer()

  def press(value, :oct), do: value |> Integer.to_string(8) |> String.to_integer()
  def press(value, :bksp), do: div(value, 10)
end
