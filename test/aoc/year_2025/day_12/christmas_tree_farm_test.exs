defmodule Aoc.Year2025.Day12.ChristmasTreeFarmTest do
  use Aoc.DayCase, async: true
  doctest Aoc.Year2025.Day12.ChristmasTreeFarm, import: true

  alias Aoc.Year2025.Day12.ChristmasTreeFarm, as: Day12

  @shapes """
  0:
  ###
  ##.
  ##.

  1:
  ###
  ##.
  .##

  2:
  .##
  ###
  ##.

  3:
  ##.
  ###
  ##.

  4:
  ###
  #..
  ###

  5:
  ###
  .#.
  ###

  """

  @example @shapes <>
             """
             4x4: 0 0 0 0 2 0
             12x5: 1 0 1 0 2 2
             12x5: 1 0 1 0 3 2
             """

  describe "part_1/1" do
    test "examples" do
      assert Day12.part_1(@example) == 2
    end

    test "each example region" do
      assert Day12.part_1(@shapes <> "4x4: 0 0 0 0 2 0\n") == 1
      assert Day12.part_1(@shapes <> "12x5: 1 0 1 0 2 2\n") == 1
      assert Day12.part_1(@shapes <> "12x5: 1 0 1 0 3 2\n") == 0
    end

    @tag day: 12, year: 2025
    test "input", %{input: input} do
      assert input |> Day12.part_1() == 595
    end
  end

  describe "part_2/1" do
    test "examples" do
    end

    @tag day: 12, year: 2025
    test "input", %{input: input} do
      assert input |> Day12.part_2() == input
    end
  end
end
