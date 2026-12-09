defmodule Aoc.Year2026.Day07.LavaFlowsTest do
  use Aoc.DayCase, async: true
  doctest Aoc.Year2026.Day07.LavaFlows, import: true
  doctest Aoc.Year2026.Day07.LavaFlows.Parser, import: true

  alias Aoc.Year2026.Day07.LavaFlows, as: Day07

  @example """
  A is at 10606,13707
  B is +17,-161 from A
  C is -91,+60 from D
  E is at 10379,13888
  G is +0,-0 from H
  SHOVEL is between F and C
  F is at 9960,13817
  D is between E and B
  """

  describe "part_1/1" do
    test "examples" do
      assert Day07.part_1(@example) == "10185,13797"
    end

    @tag day: 07, year: 2026
    test "input", %{input: input} do
      assert input |> Day07.part_1() == "14500,16325"
    end
  end

  describe "part_2/1" do
    @tag day: 07, year: 2026
    test "input", %{input: input} do
      assert input |> Day07.part_2() == "19344,15159"
    end
  end
end
