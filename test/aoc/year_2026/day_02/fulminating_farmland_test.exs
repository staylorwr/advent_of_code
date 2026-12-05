defmodule Aoc.Year2026.Day02.FulminatingFarmlandTest do
  use Aoc.DayCase, async: true
  doctest Aoc.Year2026.Day02.FulminatingFarmland, import: true

  alias Aoc.Year2026.Day02.FulminatingFarmland, as: Day02

  describe "part_1/1" do
    test "examples" do
      assert Day02.part_1("obbvb") == 16
      assert Day02.part_1("roygbv") == 11
      assert Day02.part_1("vbgyor") == 30
      assert Day02.part_1("vvvvvv") == 35
    end

    @tag day: 02, year: 2026
    test "input", %{input: input} do
      assert input |> Day02.part_1() == 3714
    end
  end

  describe "part_2/1" do
    test "examples" do
      assert Day02.part_2("rybryb") == 32
      assert Day02.part_2("vrvbvg") == 33
      assert Day02.part_2("groovyyoyo") == 55
      assert Day02.part_2("roygbvroygbvroygbv") == 103
    end

    @tag day: 02, year: 2026
    test "input", %{input: input} do
      assert input |> Day02.part_2() == 6097
    end
  end
end
