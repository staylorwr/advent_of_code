defmodule Aoc.Year2026.Day10.IcyExpanseTest do
  use Aoc.DayCase, async: true
  doctest Aoc.Year2026.Day10.IcyExpanse, import: true
  doctest Aoc.Year2026.Day10.IcyExpanse.Parser, import: true

  alias Aoc.Year2026.Day10.IcyExpanse, as: Day10

  @first """
  ###################
  #@#...#@....#@....#
  #.#.#.#.###.#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#.#.#.#.#
  #....S#...#S#...#S#
  ###################
  """

  @second """
  #########################
  #@..#.#@....#@..#.#@....#
  #.###.#.#####.#.#.#####.#
  #.....#.#...#.#.#.#.#...#
  #####.#.#.###.###.#.#.###
  #....S#....S#....S#....S#
  #########################
  """

  @third """
  #########################
  #@..#...#@....#.#@......#
  #.#.#.#.#.#####.#.#.#####
  #.#...#.#.#.....#.#.....#
  #.#######.#.###.#.#####.#
  #...#...#.#...#.#.#...#.#
  #.#.#.###.###.#.#.###.#.#
  #.#....S#.....#S#...#..S#
  #########################
  """

  describe "part_1/1" do
    test "examples" do
      assert Day10.part_1(@first) == 28
      assert Day10.part_1(@second) == 36
      assert Day10.part_1(@third) == 48
      assert Day10.part_1(Enum.join([@first, @second, @third], "\n")) == 48_384
    end

    @tag day: 10, year: 2026
    test "input", %{input: input} do
      assert input |> Day10.part_1() == 69_670_379_520
    end
  end

  describe "part_2/1" do
    test "examples" do
      assert Day10.part_2(@first) == 21
      assert Day10.part_2(@second) == 16
      assert Day10.part_2(@third) == 34
      assert Day10.part_2(Enum.join([@first, @second, @third], "\n")) == 21 * 16 * 34
    end

    @tag day: 10, year: 2026
    test "input", %{input: input} do
      assert input |> Day10.part_2() == 1_369_728_000
    end
  end
end
