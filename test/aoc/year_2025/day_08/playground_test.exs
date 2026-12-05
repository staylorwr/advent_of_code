defmodule Aoc.Year2025.Day08.PlaygroundTest do
  use Aoc.DayCase, async: true
  doctest Aoc.Year2025.Day08.Playground, import: true

  alias Aoc.Year2025.Day08.Playground, as: Day08

  @example """
  162,817,812
  57,618,57
  906,360,560
  592,479,940
  352,342,300
  466,668,158
  542,29,236
  431,825,988
  739,650,466
  52,470,668
  216,146,977
  819,987,18
  117,168,530
  805,96,715
  346,949,466
  970,615,88
  941,993,340
  862,61,35
  984,92,344
  425,690,689
  """

  describe "part_1/1" do
    test "examples" do
      assert Day08.part_1(@example, 10) == 40
    end

    @tag day: 08, year: 2025
    test "input", %{input: input} do
      assert input |> Day08.part_1() == 164_475
    end
  end

  describe "part_2/1" do
    test "examples" do
      assert Day08.part_2(@example) == 25_272
    end

    @tag day: 08, year: 2025
    test "input", %{input: input} do
      assert input |> Day08.part_2() == 169_521_198
    end
  end
end
