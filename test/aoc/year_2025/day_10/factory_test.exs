defmodule Aoc.Year2025.Day10.FactoryTest do
  use Aoc.DayCase, async: true
  doctest Aoc.Year2025.Day10.Factory, import: true

  alias Aoc.Year2025.Day10.Factory, as: Day10

  @example """
  [.##.] (3) (1,3) (2) (2,3) (0,2) (0,1) {3,5,4,7}
  [...#.] (0,2,3,4) (2,3) (0,4) (0,1,2) (1,2,3,4) {7,5,12,7,2}
  [.###.#] (0,1,2,3,4) (0,3,4) (0,1,2,4,5) (1,2) {10,11,11,5,10,5}
  """

  describe "part_1/1" do
    test "examples" do
      assert Day10.part_1(@example) == 7
    end

    @tag day: 10, year: 2025
    test "input", %{input: input} do
      assert input |> Day10.part_1() == 477
    end
  end

  describe "part_2/1" do
    test "examples" do
      assert Day10.part_2(@example) == 33
    end

    @tag day: 10, year: 2025
    test "input", %{input: input} do
      assert input |> Day10.part_2() == 17_970
    end
  end
end
