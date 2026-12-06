defmodule Aoc.Year2026.Day05.RhythmicFactoryTest do
  use Aoc.DayCase, async: true
  doctest Aoc.Year2026.Day05.RhythmicFactory, import: true
  doctest Aoc.Year2026.Day05.RhythmicFactory.Parser, import: true

  alias Aoc.Year2026.Day05.RhythmicFactory, as: Day05

  @example "[9] [*9] [/2] [1->9] [oct] [bksp]"

  describe "part_1/1" do
    test "examples" do
      assert Day05.part_1(@example) == 4268
    end

    @tag day: 05, year: 2026
    test "input", %{input: input} do
      assert input |> Day05.part_1() == 19953
    end
  end

  describe "part_2/1" do
    test "examples" do
      assert Day05.part_2(@example) == 35_332_647
    end

    @tag day: 05, year: 2026
    test "input", %{input: input} do
      assert input |> Day05.part_2() == 39_567_867
    end
  end
end
