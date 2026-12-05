defmodule Aoc.Year2026.Day03.FoggyForestTest do
  use Aoc.DayCase, async: true
  doctest Aoc.Year2026.Day03.FoggyForest, import: true

  alias Aoc.Year2026.Day03.FoggyForest, as: Day03

  @one_a """
  #...#
  .....
  .....
  .....
  #...#
  """

  @one_b """
  .#..#
  .....
  .....
  .#..#
  .....
  """

  @one_c """
  .....
  .....
  .##..
  .##..
  .....
  """

  @one_d """
  #.###
  .##.#
  ##.##
  .#.#.
  .##.#
  """

  @two_a """
  #..#
  .##.
  .##.
  #..#
  """

  @two_b """
  #...#
  .....
  ..#.#
  .....
  #.#.#
  """

  @two_c """
  #...#..
  .......
  ..#...#
  .......
  #...#..
  .......
  ..#...#
  """

  @two_d """
  .##..
  .##.#
  .....
  #.##.
  ..##.
  """

  @five """
  #.#.#
  .....
  #.#.#
  .....
  #.#.#
  """

  @thirty """
  #####
  #####
  #####
  #####
  #####
  """

  @rot_one_a """
  #...#
  .....
  .....
  .....
  #...#
  """

  @rot_one_b """
  .#...
  ....#
  .....
  #....
  ...#.
  """

  @rot_one_c """
  ..#..
  .....
  #...#
  .....
  ..#..
  """

  @rot_one_d """
  ....#..
  .......
  #......
  .......
  ......#
  .......
  ..#....
  """

  @rot_six_a """
  #..#..#
  .......
  .......
  #..#..#
  .......
  .......
  #..#..#
  """

  @rot_six_b """
  ..#....
  ....#..
  .#....#
  ...#...
  #....#.
  ..#....
  ....#..
  """

  @rot_full """
  #######
  #######
  #######
  #######
  #######
  #######
  #######
  """

  describe "part_1/1" do
    test "examples" do
      assert Day03.part_1(@one_a) == 1
      assert Day03.part_1(@one_b) == 1
      assert Day03.part_1(@one_c) == 1
      assert Day03.part_1(@one_d) == 1
      assert Day03.part_1(@two_a) == 2
      assert Day03.part_1(@two_b) == 2
      assert Day03.part_1(@two_c) == 2
      assert Day03.part_1(@two_d) == 2
      assert Day03.part_1(@five) == 5
      assert Day03.part_1(@thirty) == 30
    end

    @tag day: 03, year: 2026
    test "input", %{input: input} do
      assert input |> Day03.part_1() == 361
    end
  end

  describe "part_2/1" do
    test "examples" do
      assert Day03.part_2(@rot_one_a) == 1
      assert Day03.part_2(@rot_one_b) == 1
      assert Day03.part_2(@rot_one_c) == 1
      assert Day03.part_2(@rot_one_d) == 1
      assert Day03.part_2(@rot_six_a) == 6
      assert Day03.part_2(@rot_six_b) == 6
      assert Day03.part_2(@one_d) == 5
      assert Day03.part_2(@rot_full) == 196
    end

    @tag day: 03, year: 2026
    test "input", %{input: input} do
      assert input |> Day03.part_2() == 1880
    end
  end
end
