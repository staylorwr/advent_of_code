defmodule Aoc.Year2026.Day08.WordPassTest do
  use Aoc.DayCase, async: true
  doctest Aoc.Year2026.Day08.WordPass, import: true
  doctest Aoc.Year2026.Day08.WordPass.Parser, import: true

  alias Aoc.Year2026.Day08.WordPass, as: Day08

  @example """
  Seed: abcde
  Password start: 60
  Password length: 8
  """

  describe "part_1/1" do
    test "examples" do
      assert Day08.part_1(@example) == "dceacbed"
    end

    @tag day: 08, year: 2026
    test "input", %{input: input} do
      assert input |> Day08.part_1() == "sdpbwhcbpghcssbw"
    end
  end

  describe "part_2/1" do
    test "examples" do
      assert Day08.part_2(@example) == "edebcaac"
    end

    @tag day: 08, year: 2026
    test "input", %{input: input} do
      assert input |> Day08.part_2() == "dppcsdpghwbsdpgc"
    end
  end
end
