defmodule Aoc.Year2026.Day01.DustyShedTest do
  use Aoc.DayCase, async: true
  doctest Aoc.Year2026.Day01.DustyShed, import: true

  alias Aoc.Year2026.Day01.DustyShed, as: Day01

  @example """
  57
  57
  55
  57
  76
  78
  57
  45
  43
  78
  43
  76
  43
  78
  57
  45
  57
  76
  43
  43
  76
  """

  describe "part_1/1" do
    test "examples" do
      assert Day01.part_1(@example) == 186_276
    end

    @tag day: 01, year: 2026
    test "input", %{input: input} do
      assert input |> Day01.part_1() == 208_811_148
    end
  end

  describe "part_2/1" do
    test "examples" do
      assert Day01.part_2(@example) == 193_050
    end

    @tag day: 01, year: 2026
    test "input", %{input: input} do
      assert input |> Day01.part_2() == 250 * 384 * 382
    end
  end
end
