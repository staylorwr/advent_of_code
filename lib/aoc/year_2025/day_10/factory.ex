defmodule Aoc.Year2025.Day10.Factory do
  alias __MODULE__.Parser

  defmodule Parser do
    @doc "Returns a list of %{lights: [bool], buttons: [[index]], joltages: [int]}."
    def parse(input) do
      input
      |> String.split("\n", trim: true)
      |> Enum.map(&parse_machine/1)
    end

    defp parse_machine(line) do
      [lights | rest] = String.split(line, " ")
      {buttons, [joltages]} = Enum.split(rest, -1)

      %{
        lights: lights |> String.slice(1..-2//1) |> String.graphemes() |> Enum.map(&(&1 == "#")),
        buttons: Enum.map(buttons, &numbers/1),
        joltages: numbers(joltages)
      }
    end

    defp numbers(group) do
      group
      |> String.slice(1..-2//1)
      |> String.split(",")
      |> Enum.map(&String.to_integer/1)
    end
  end

  import Bitwise

  def part_1(input) do
    input
    |> Parser.parse()
    |> Enum.map(&fewest_presses_for_lights/1)
    |> Enum.sum()
  end

  def part_2(input) do
    input
    |> Parser.parse()
    |> Enum.map(&fewest_presses_for_joltage/1)
    |> Enum.sum()
  end

  # For any solution, the buttons pressed an odd number of times (S) fix the
  # parity of every counter. Removing one press of each button in S leaves every
  # count even, i.e. twice a solution for (target - S) / 2. So
  #
  #   f(target) = min over S with matching parity of |S| + 2 * f((target - S) / 2)
  #
  # Trying every parity-compatible S is exhaustive, and targets halve each level.
  defp fewest_presses_for_joltage(%{buttons: buttons, joltages: joltages}) do
    width = length(joltages)

    by_parity =
      buttons
      |> Enum.map(fn indices -> for i <- 0..(width - 1), do: if(i in indices, do: 1, else: 0) end)
      |> subsets()
      |> Enum.group_by(fn {vector, _size} -> parity(vector) end)

    {presses, _memo} = solve(joltages, by_parity, %{})
    presses
  end

  defp solve(target, by_parity, memo) do
    cond do
      Enum.all?(target, &(&1 == 0)) ->
        {0, memo}

      Map.has_key?(memo, target) ->
        {memo[target], memo}

      true ->
        {best, memo} =
          by_parity
          |> Map.get(parity(target), [])
          |> Enum.filter(fn {vector, _size} ->
            Enum.all?(Enum.zip(vector, target), fn {v, t} -> v <= t end)
          end)
          |> Enum.reduce({:infinity, memo}, fn {vector, size}, {best, memo} ->
            half = Enum.zip_with(target, vector, fn t, v -> div(t - v, 2) end)
            {rest, memo} = solve(half, by_parity, memo)
            {min_presses(best, add(size, double(rest))), memo}
          end)

        {best, Map.put(memo, target, best)}
    end
  end

  # Every subset of buttons as {summed counter vector, number of buttons}.
  defp subsets(vectors) do
    zero = vectors |> hd() |> Enum.map(fn _ -> 0 end)

    Enum.reduce(vectors, [{zero, 0}], fn vector, acc ->
      acc ++ Enum.map(acc, fn {sum, size} -> {Enum.zip_with(sum, vector, &+/2), size + 1} end)
    end)
  end

  defp parity(vector), do: Enum.map(vector, &rem(&1, 2))

  defp double(:infinity), do: :infinity
  defp double(n), do: 2 * n

  defp add(_size, :infinity), do: :infinity
  defp add(size, n), do: size + n

  defp min_presses(:infinity, b), do: b
  defp min_presses(a, :infinity), do: a
  defp min_presses(a, b), do: min(a, b)

  # Pressing a button twice undoes it, so each button is pressed 0 or 1 times:
  # find the smallest set of button bitmasks that XORs to the target pattern.
  defp fewest_presses_for_lights(%{lights: lights, buttons: buttons}) do
    target =
      lights
      |> Enum.with_index()
      |> Enum.reduce(0, fn {on, i}, acc -> if on, do: acc ||| 1 <<< i, else: acc end)

    masks = Enum.map(buttons, fn indices -> Enum.reduce(indices, 0, &(&2 ||| 1 <<< &1)) end)

    Enum.find(0..length(masks), fn size ->
      masks
      |> combinations(size)
      |> Enum.any?(&(Enum.reduce(&1, 0, fn m, acc -> bxor(m, acc) end) == target))
    end)
  end

  defp combinations(_list, 0), do: [[]]
  defp combinations([], _size), do: []

  defp combinations([head | tail], size) do
    Enum.map(combinations(tail, size - 1), &[head | &1]) ++ combinations(tail, size)
  end
end
