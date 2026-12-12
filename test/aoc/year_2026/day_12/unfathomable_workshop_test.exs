defmodule Aoc.Year2026.Day12.UnfathomableWorkshopTest do
  use Aoc.DayCase, async: true
  doctest Aoc.Year2026.Day12.UnfathomableWorkshop, import: true
  doctest Aoc.Year2026.Day12.UnfathomableWorkshop.Parser, import: true

  alias Aoc.Year2026.Day12.UnfathomableWorkshop, as: Day12

  @example """
  Room "T":

  92tt9
  2929t
  TTt2T
  ttt29
  99t9t

  ##.##
  ##..#
  ..#..
  #...#
  ##.##


  Room "t":

  t9tt9
  9t2tt
  t9t9t
  tt22t
  9tt29

  ##.##
  ##..#
  ..#..
  #..##
  ##.##


  Room "9":

  92229
  ttt9t
  t2ttt
  t9t29
  9tt9t

  ##.##
  ###.#
  ..#..
  #.###
  ##.##


  Room "2":

  92299
  222t2
  222t2
  9t222
  29229

  ##.##
  #..##
  ..#..
  ##..#
  ##.##
  """

  describe "part_1/1" do
    test "examples" do
      rooms = Day12.Parser.parse(@example)
      assert Day12.fewest_steps(rooms, 0) == 40
      assert Day12.fewest_steps(rooms, 8) == 19_472_200
      assert @example |> Day12.part_1() == 19_472_200
    end

    @tag day: 12, year: 2026
    test "input", %{input: input} do
      assert input |> Day12.part_1() == 1_081_927_349_289_874
    end
  end
end
