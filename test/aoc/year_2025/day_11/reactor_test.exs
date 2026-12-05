defmodule Aoc.Year2025.Day11.ReactorTest do
  use Aoc.DayCase, async: true
  doctest Aoc.Year2025.Day11.Reactor, import: true

  alias Aoc.Year2025.Day11.Reactor, as: Day11

  @example """
  aaa: you hhh
  you: bbb ccc
  bbb: ddd eee
  ccc: ddd eee fff
  ddd: ggg
  eee: out
  fff: out
  ggg: out
  hhh: ccc fff iii
  iii: out
  """

  describe "part_1/1" do
    test "examples" do
      assert Day11.part_1(@example) == 5
    end

    @tag day: 11, year: 2025
    test "input", %{input: input} do
      assert input |> Day11.part_1() == 758
    end
  end

  describe "part_2/1" do
    test "examples" do

    end

    @tag day: 11, year: 2025
    test "input", %{input: input} do
      assert input |> Day11.part_2() == input
    end
  end
end
