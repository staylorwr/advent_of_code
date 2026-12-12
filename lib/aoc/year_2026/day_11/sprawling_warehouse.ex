defmodule Aoc.Year2026.Day11.SprawlingWarehouse do
  @moduledoc ~S"""
  ## --- Day 11: Sprawling Warehouse ---

  The Elves bring the train to a stop at a massive storage facility that seems
  to go on forever. Due to its proximity to the North Pole complex, a vast array
  of useful things have been staged here. Today, the Elves just need to grab the
  official North Pole hard copy of *pi*.

  You all make your way inside and find the on-duty warehouse manager. He
  explains that the bad weather recently caused a nearby tree to fall and take
  out the power lines for the facility. Although they managed to repair the
  power lines, the brief power outage had given one of the Elves an opportunity
  to take a walk, during which she found a particularly cool rock. When she
  brought the rock back, another Elf got a little too excited about it,
  startling yet another Elf across the warehouse, who spilled his coffee on the
  only computer old enough to run the warehouse logistics software that tracks
  where items are located.

  They do have a backup copy of the warehouse logistics software (your puzzle
  input), but no computer to run it on. Fortunately, he *does* remember that the
  *official North Pole hard copy of pi* is item number *`2026`*. You should be
  able to feed that item number into the software to get the location of pi.

  The logistics software runs on a computer that has only a single
  [register](https://en.wikipedia.org/wiki/Hardware_register) called the
  *accumulator*, or `acc` for short. The software is written in a simple but
  unusual assembly language which only has two instructions:

  - `acc = acc + X` takes the current value of the accumulator, adds `X` to it,
    and stores the result back into the accumulator.
  - `acc = X - acc` takes the value `X`, subtracts the value of the accumulator
    from it, and stores the result into the accumulator.

  So, if the accumulator contains `11`, the instruction `acc = acc + -3` would
  change the accumulator to `8`. After that, the instruction `acc = 93 - acc`
  would change the accumulator to `85`.

  Optionally, any instruction can be modified by a single conditional expression
  which appears after the instruction. This condition can be in one of two
  forms:

  - `... if acc < Y` means the instruction is only run if the accumulator's
    value is less than `Y`.
  - `... if acc > Y` means the instruction is only run if the accumulator's
    value is greater than `Y`.

  So, if the accumulator starts with the value `90`, running the instruction
  `acc = acc + 10 if acc < 100` would change the accumulator to `100`. If the
  same instruction were run a second time, it would do nothing, leaving `100` in
  the accumulator.

  For example, suppose you had the following logistics software:

  ```
  acc = acc + 48 if acc < 460
  acc = 1538 - acc
  acc = 2109 - acc if acc > 1055
  acc = acc + 513
  acc = acc + -8 if acc > 1554
  acc = 3937 - acc
  acc = 4773 - acc if acc > 2385
  acc = acc + 1 if acc > 2380
  acc = 4765 - acc if acc < 2382
  acc = acc + -1 if acc < 2384
  acc = 4769 - acc if acc < 2385
  acc = acc + -359
  ```

  To run the program, initialize the accumulator to the item number of the item
  you would like to locate, `2026`. Then, execute each instruction from top to
  bottom. Afterward, the accumulator will contain the ID of the location where
  that item is stored.

  In the above example, running the logistics software on item number `2026`
  produces a location ID of *`3545`*.

  *What location ID does the logistics software report for item number `2026`?*

  ## --- Part Two ---

  You and the other Elves head over to the location you identified. However,
  instead of finding the official North Pole hard copy of pi, you only find a
  book titled "Warehouse Logistics Software Operation Manual".

  According to the manual, someone misremembered what the logistics software
  actually does. Rather than taking an item number and returning its location
  ID, *the logistics software actually takes a location ID and returns the item
  number of the item stored there*.

  Location IDs are integers, but are otherwise unconstrained; they can even be
  negative! The Elves need the complete hard copy of pi and can't afford to miss
  any pieces, so you need to figure out *every* location ID which produces the
  item number of the hard copy, `2026`.

  In the above example, there are exactly *`40`* location IDs which produce item
  number `2026`:

  ```
  412, 415, 416, 421, 422, 423, 424, 429, 430, 433, 438, 441, 442, 447,
  448, 449, 450, 455, 456, 459, 460, 463, 464, 469, 470, 471, 472, 477,
  478, 481, 486, 489, 490, 495, 496, 497, 498, 503, 504, 507
  ```

  *How many location IDs produce item number `2026`?*
  """

  alias __MODULE__.Parser

  @item 2026

  defmodule Parser do
    @line ~r/^acc = (?:acc \+ (-?\d+)|(-?\d+) - acc)(?: if acc ([<>]) (-?\d+))?$/

    @doc """
    Parses each line into `{op, x, condition}`, where `op` is `:add` or
    `:sub` and `condition` is `nil`, `{:<, y}` or `{:>, y}`.

        iex> parse("acc = acc + -3\\nacc = 93 - acc if acc > 5\\n")
        [{:add, -3, nil}, {:sub, 93, {:>, 5}}]
    """
    def parse(input) do
      input
      |> String.split("\n", trim: true)
      |> Enum.map(fn line ->
        [_ | captures] = Regex.run(@line, line)
        captures |> Enum.concat(List.duplicate("", 4 - length(captures))) |> instruction()
      end)
    end

    defp instruction(["", sub, cmp, y]), do: {:sub, String.to_integer(sub), condition(cmp, y)}
    defp instruction([add, _, cmp, y]), do: {:add, String.to_integer(add), condition(cmp, y)}

    defp condition("", _), do: nil
    defp condition("<", y), do: {:<, String.to_integer(y)}
    defp condition(">", y), do: {:>, String.to_integer(y)}
  end

  def part_1(input) do
    input
    |> Parser.parse()
    |> run(@item)
  end

  def part_2(input) do
    input
    |> Parser.parse()
    |> locations(@item)
    |> Enum.sum_by(fn {lo, hi} -> hi - lo + 1 end)
  end

  @doc """
  Every starting accumulator that the program sends to `target`, as sorted,
  disjoint, inclusive `{lo, hi}` intervals. Works backwards from the last
  instruction, pulling the set of values back through each step.

      iex> locations([{:add, 1, nil}, {:sub, 10, {:>, 3}}], 5)
      [{4, 4}]
  """
  def locations(program, target) do
    program
    |> Enum.reverse()
    |> Enum.reduce([{target, target}], &preimage/2)
  end

  # Values before the step: those meeting the condition whose image is in
  # `set`, plus those failing it that are already in `set`.
  defp preimage({op, x, condition}, set) do
    {meets, fails} = split(condition)

    set
    |> Enum.map(&invert(op, x, &1))
    |> intersect(meets)
    |> Enum.concat(intersect(set, fails))
    |> normalize()
  end

  defp invert(:add, x, {lo, hi}), do: {lo - x, hi - x}
  defp invert(:sub, x, {lo, hi}), do: {x - hi, x - lo}

  # Condition and its complement as bounds; nil is unbounded.
  defp split(nil), do: {{nil, nil}, nil}
  defp split({:<, y}), do: {{nil, y - 1}, {y, nil}}
  defp split({:>, y}), do: {{y + 1, nil}, {nil, y}}

  defp intersect(_set, nil), do: []

  defp intersect(set, {min, max}) do
    for {lo, hi} <- set,
        lo = if(min, do: max(lo, min), else: lo),
        hi = if(max, do: min(hi, max), else: hi),
        lo <= hi,
        do: {lo, hi}
  end

  defp normalize(set) do
    set
    |> Enum.sort()
    |> Enum.reduce([], fn
      {lo, hi}, [{plo, phi} | rest] when lo <= phi + 1 -> [{plo, max(hi, phi)} | rest]
      interval, acc -> [interval | acc]
    end)
    |> Enum.reverse()
  end

  def run(program, acc), do: Enum.reduce(program, acc, &step/2)

  defp step({op, x, condition}, acc),
    do: if(holds?(condition, acc), do: apply_op(op, x, acc), else: acc)

  defp holds?(nil, _acc), do: true
  defp holds?({:<, y}, acc), do: acc < y
  defp holds?({:>, y}, acc), do: acc > y

  defp apply_op(:add, x, acc), do: acc + x
  defp apply_op(:sub, x, acc), do: x - acc
end
