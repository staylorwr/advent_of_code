defmodule Aoc.Year2026.Day04.PerilousPierTest do
  use Aoc.DayCase, async: true
  doctest Aoc.Year2026.Day04.PerilousPier, import: true

  alias Aoc.Year2026.Day04.PerilousPier, as: Day04

  @example """
  rgbrgbrgbr
  ?rv
  o??v???y
  ??bg?v??
  ??b?????
  ???
  """

  @long_example """
  rro??
  ?g
  ?g???
  ??r?????
  ??g?
  ??
  yy?v?o
  ???v
  b?g??
  ?y??v?or
  ????r?o
  ??
  ?????
  ?r??v?r
  """

  describe "part_1/1" do
    test "examples" do
      assert Day04.part_1(@example) == 16
      assert Day04.part_1("rgbrgbrgbr") == 3
      assert Day04.part_1("?rv") == 2
      assert Day04.part_1("??bg?v??") == 4
      assert Day04.part_1("??b?????") == 1
      assert Day04.part_1("???") == 1
    end

    @tag day: 04, year: 2026
    test "input", %{input: input} do
      assert input |> Day04.part_1() == 7874
    end
  end

  describe "part_2/1" do
    test "examples" do
      assert Day04.part_2(@long_example) == 16
    end

    @tag day: 04, year: 2026
    test "input", %{input: input} do
      assert input |> Day04.part_2() == 1772
    end
  end
end
