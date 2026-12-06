defmodule Aoc.Year2026.Day06.ObscuredAirfieldTest do
  use Aoc.DayCase, async: true
  doctest Aoc.Year2026.Day06.ObscuredAirfield, import: true
  doctest Aoc.Year2026.Day06.ObscuredAirfield.Parser, import: true

  alias Aoc.Year2026.Day06.ObscuredAirfield, as: Day06

  @example """
  7-8
  6-9,8
  1-4,6
  5-7,6,2
  9-2,4
  3-1
  8-3
  """

  describe "part_1/1" do
    test "examples" do
      assert Day06.part_1(@example) == 6
    end

    @tag day: 06, year: 2026
    test "input", %{input: input} do
      assert input |> Day06.part_1() == 535
    end
  end

  describe "part_2/1" do
    test "examples" do
      anchors = %{1 => {11, 20}, 2 => {10, 22}, 3 => {12, 20}}
      assert Day06.part_2(@example, anchors, 7) == "12,22"
    end

    @tag day: 06, year: 2026
    test "input", %{input: input} do
      assert input |> Day06.part_2() == "41,37"
    end
  end
end
