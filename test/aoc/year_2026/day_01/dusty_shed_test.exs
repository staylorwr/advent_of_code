defmodule Aoc.Year2026.Day01.DustyShedTest do
  use Aoc.DayCase, async: true
  doctest Aoc.Year2026.Day01.DustyShed, import: true

  alias Aoc.Year2026.Day01.DustyShed, as: Day01

  describe "part_1/1" do
    test "examples" do

    end

    @tag day: 01, year: 2026
    test "input", %{input: input} do
      assert input |> Day01.part_1() == input
    end
  end

  describe "part_2/1" do
    test "examples" do

    end

    @tag day: 01, year: 2026
    test "input", %{input: input} do
      assert input |> Day01.part_2() == input
    end
  end
end
