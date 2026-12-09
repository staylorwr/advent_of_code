defmodule Aoc.Year2026.Day09.PeacefulParlorTest do
  use Aoc.DayCase, async: true
  doctest Aoc.Year2026.Day09.PeacefulParlor, import: true
  doctest Aoc.Year2026.Day09.PeacefulParlor.Parser, import: true

  alias Aoc.Year2026.Day09.PeacefulParlor, as: Day09

  @small """
  ...#..
  ......
  F...F.
  L..7..
  ......
  ...#..
  """

  @tiny """
  F-7
  |#|
  L-J
  """

  @large """
  ..........
  .|.F..|...
  ..|....-..
  ...L.F-..J
  L...#...-.
  .....-...|
  ..7#L..|..
  |.........
  ..||..-.-.
  ..........
  """

  describe "part_1/1" do
    test "examples" do
      assert Day09.part_1(@small) == 290_521
      assert Day09.part_1(@tiny) == 50_104
      assert Day09.part_1(@large) == 1_853_455
    end

    @tag day: 09, year: 2026
    test "input", %{input: input} do
      assert input |> Day09.part_1() == 7_917_554_176
    end
  end

  describe "part_2/1" do
    test "examples" do
      assert Day09.part_2(@small) == 662_985
      assert Day09.part_2(@large) == 2_663_193
    end

    @tag day: 09, year: 2026
    test "input", %{input: input} do
      assert input |> Day09.part_2() == 8_650_695_882
    end
  end
end
