defmodule Aoc.Year2025.Day09.MovieTheaterTest do
  use Aoc.DayCase, async: true
  doctest Aoc.Year2025.Day09.MovieTheater, import: true

  alias Aoc.Year2025.Day09.MovieTheater, as: Day09

  @example """
  7,1
  11,1
  11,7
  9,7
  9,5
  2,5
  2,3
  7,3
  """

  describe "part_1/1" do
    test "examples" do
      assert Day09.part_1(@example) == 50
    end

    @tag day: 09, year: 2025
    test "input", %{input: input} do
      assert input |> Day09.part_1() == 4_763_509_452
    end
  end

  describe "part_2/1" do
    test "examples" do
      assert Day09.part_2(@example) == 24
    end

    @tag day: 09, year: 2025
    test "input", %{input: input} do
      assert input |> Day09.part_2() == 1_516_897_893
    end
  end
end
