defmodule Aoc.Year2025.Day07.LaboratoriesTest do
  use Aoc.DayCase, async: true
  doctest Aoc.Year2025.Day07.Laboratories, import: true

  alias Aoc.Year2025.Day07.Laboratories, as: Day07

  @example """
  .......S.......
  ...............
  .......^.......
  ...............
  ......^.^......
  ...............
  .....^.^.^.....
  ...............
  ....^.^...^....
  ...............
  ...^.^...^.^...
  ...............
  ..^...^.....^..
  ...............
  .^.^.^.^.^...^.
  ...............
  """

  describe "part_1/1" do
    test "examples" do
      assert Day07.part_1(@example) == 21
    end

    @tag day: 07, year: 2025
    test "input", %{input: input} do
      assert input |> Day07.part_1() == 1698
    end
  end

  describe "part_2/1" do
    test "examples" do
      assert Day07.part_2(@example) == 40
    end

    @tag day: 07, year: 2025
    test "input", %{input: input} do
      assert input |> Day07.part_2() == 95_408_386_769_474
    end
  end
end
