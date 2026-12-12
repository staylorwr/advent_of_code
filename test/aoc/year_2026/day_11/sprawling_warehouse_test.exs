defmodule Aoc.Year2026.Day11.SprawlingWarehouseTest do
  use Aoc.DayCase, async: true
  doctest Aoc.Year2026.Day11.SprawlingWarehouse, import: true
  doctest Aoc.Year2026.Day11.SprawlingWarehouse.Parser, import: true

  alias Aoc.Year2026.Day11.SprawlingWarehouse, as: Day11

  @example """
  acc = acc + 48 if acc < 460
  acc = 1538 - acc
  acc = 2109 - acc if acc > 1055
  acc = acc + 513
  acc = acc + -8 if acc > 1554
  acc = 3937 - acc
  acc = 4773 - acc if acc > 2385
  acc = acc + 1 if acc > 2380
  acc = 4765 - acc if acc < 2382
  acc = acc + -1 if acc < 2384
  acc = 4769 - acc if acc < 2385
  acc = acc + -359
  """

  describe "part_1/1" do
    test "examples" do
      assert @example |> Day11.part_1() == 3545
    end

    @tag day: 11, year: 2026
    test "input", %{input: input} do
      assert input |> Day11.part_1() == 25_520_871
    end
  end

  describe "part_2/1" do
    test "examples" do
    end

    @tag day: 11, year: 2026
    test "input", %{input: input} do
      assert input |> Day11.part_2() == 272_529_317_729_202
    end
  end
end
