defmodule Aoc.Year2026.Day10.IcyExpanse do
  @moduledoc ~S"""
  ## --- Day 10: Icy Expanse ---

  The train comes to rest alongside a large frozen lake. The thick layer of ice
  makes the lakebed an ideal location for harvesting *time crystals*, which are
  absolutely critical for... actually, nobody seems to know what they're for.
  But you apparently need a lot of them.

  The time crystals are harvested by groups of robots; to prevent interference,
  each group of robots is isolated from the others. Before time crystals can be
  safely collected from a particular group of robots, all of the robots need to
  be *simultaneously safe* in specially-shielded shelters.

  Each robot's area is mildly labyrinthian; after hearing stories of your
  adventures on [Neptune](https://adventofcode.com/2019/day/18), the Elves have
  asked if you can help *navigate the robots to safety*. They would like to
  minimize the amount of time that the delicate harvesting operations are
  disrupted.

  Fortunately, the Elves already have a complete map of the region managed by
  each group of robots (your puzzle input). Regions are separated by blank
  lines; each region consists of *paths* (`.`), *crystals* (`#`), *robots*
  (`@`), and *shelters* (`S`). (Robots are shown in their starting position;
  each robot starts on a path tile.) For example:

  ```
  ###################
  #@#...#@....#@....#
  #.#.#.#.###.#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#.#.#.#.#
  #....S#...#S#...#S#
  ###################

  #########################
  #@..#.#@....#@..#.#@....#
  #.###.#.#####.#.#.#####.#
  #.....#.#...#.#.#.#.#...#
  #####.#.#.###.###.#.#.###
  #....S#....S#....S#....S#
  #########################

  #########################
  #@..#...#@....#.#@......#
  #.#.#.#.#.#####.#.#.#####
  #.#...#.#.#.....#.#.....#
  #.#######.#.###.#.#####.#
  #...#...#.#...#.#.#...#.#
  #.#.#.###.###.#.#.###.#.#
  #.#....S#.....#S#...#..S#
  #########################
  ```

  As many times as you need to, you can send any single robot an *instruction*
  to move up, down, left, or right. For each region, you need to determine the
  *fewest instructions* required to move all robots onto a shelter. Robots may
  only occupy paths or shelters; they will never move onto crystals, as doing so
  would disrupt them. Two robots may not simultaneously occupy the same path or
  shelter.

  Consider the first region in the above example:

  ```
  ###################
  #@#...#@....#@....#
  #.#.#.#.###.#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#.#.#.#.#
  #....S#...#S#...#S#
  ###################
  ```

  This region contains three robots and three shelters. The fewest instructions
  required to place all three robots in separate shelters is *`28`*; one way to
  do this is:

  - The leftmost robot can move to a shelter in `8` instructions: `DDDDRRRR`
  - The middle robot can move to a shelter in `8` instructions: `RRRRDDDD`
  - The last robot can move to a shelter in `12` instructions: `DDDDRRUURRDD`

  The second region contains four robots. The fewest instructions required to
  place all four robots in shelters is *`36`*.

  The third region contains three robots. The fewest instructions required to
  place all three robots in shelters is *`48`*.

  Due to issues with signal interference, the Elves need to know what you get if
  you *multiply together* the minimum instructions required for each region. In
  this example, this product is 28 * 36 * 48 = *`48384`*.

  For each region, determine the minimum number of instructions required to move
  every robot in that region into its own shelter. *What do you get if you
  multiply these values together?*

  ## --- Part Two ---

  Unfortunately, transmitting the instruction sequences you've proposed would
  generate too much interference and risk destabilizing the time crystals.

  There is an alternative that could reduce the amount of transmitted data, but
  it's experimental and harder to use: *broadcast mode*.

  In broadcast mode, you can no longer send instructions to a single robot.
  Instead, you can only send an instruction to *all robots in a group*. So, if
  you send a group an instruction to move right, *every robot* in the group will
  move right if it is able to do so (and will otherwise do nothing).

  For each group, you need to find the minimum number of instructions required
  so that *every robot is in a shelter* at the same time. Robots don't all need
  to *enter* the shelter at the same time; robots can wait in shelters while
  other robots in the group finish their journey. However, robots *still follow
  instructions* while in a shelter; if a robot is in a shelter but receives an
  instruction it can follow, *it will leave the shelter*, and will need to be
  instructed to return to it.

  Using broadcast mode, the group of robots in the first region of the above
  example can be moved into shelters after only *`21`* instructions. One way to
  achieve this is via `RRRRDLLLLDDDDRRUURRDD`:

  ```
  Initial state:
  ###################
  #@#...#@....#@....#
  #.#.#.#.###.#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#.#.#.#.#
  #....S#...#S#...#S#
  ###################

  After instruction 1 (right):
  ###################
  #@#...#.@...#.@...#
  #.#.#.#.###.#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#.#.#.#.#
  #....S#...#S#...#S#
  ###################

  After instruction 2 (right):
  ###################
  #@#...#..@..#..@..#
  #.#.#.#.###.#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#.#.#.#.#
  #....S#...#S#...#S#
  ###################

  After instruction 3 (right):
  ###################
  #@#...#...@.#...@.#
  #.#.#.#.###.#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#.#.#.#.#
  #....S#...#S#...#S#
  ###################

  After instruction 4 (right):
  ###################
  #@#...#....@#....@#
  #.#.#.#.###.#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#.#.#.#.#
  #....S#...#S#...#S#
  ###################

  After instruction 5 (down):
  ###################
  #.#...#.....#....@#
  #@#.#.#.###@#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#.#.#.#.#
  #....S#...#S#...#S#
  ###################

  After instruction 6 (left):
  ###################
  #.#...#.....#...@.#
  #@#.#.#.###@#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#.#.#.#.#
  #....S#...#S#...#S#
  ###################

  After instruction 7 (left):
  ###################
  #.#...#.....#..@..#
  #@#.#.#.###@#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#.#.#.#.#
  #....S#...#S#...#S#
  ###################

  After instruction 8 (left):
  ###################
  #.#...#.....#.@...#
  #@#.#.#.###@#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#.#.#.#.#
  #....S#...#S#...#S#
  ###################

  After instruction 9 (left):
  ###################
  #.#...#.....#@....#
  #@#.#.#.###@#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#.#.#.#.#
  #....S#...#S#...#S#
  ###################

  After instruction 10 (down):
  ###################
  #.#...#.....#.....#
  #.#.#.#.###.#@#####
  #@..#.#.#.#@#.#...#
  #.#####.#.#.#.#.#.#
  #....S#...#S#...#S#
  ###################

  After instruction 11 (down):
  ###################
  #.#...#.....#.....#
  #.#.#.#.###.#.#####
  #...#.#.#.#.#@#...#
  #@#####.#.#@#.#.#.#
  #....S#...#S#...#S#
  ###################

  After instruction 12 (down):
  ###################
  #.#...#.....#.....#
  #.#.#.#.###.#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#.#@#.#.#
  #@...S#...#@#...#S#
  ###################

  After instruction 13 (down):
  ###################
  #.#...#.....#.....#
  #.#.#.#.###.#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#.#.#.#.#
  #@...S#...#@#@..#S#
  ###################

  After instruction 14 (right):
  ###################
  #.#...#.....#.....#
  #.#.#.#.###.#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#.#.#.#.#
  #.@..S#...#@#.@.#S#
  ###################

  After instruction 15 (right):
  ###################
  #.#...#.....#.....#
  #.#.#.#.###.#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#.#.#.#.#
  #..@.S#...#@#..@#S#
  ###################

  After instruction 16 (up):
  ###################
  #.#...#.....#.....#
  #.#.#.#.###.#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#@#.#@#.#
  #..@.S#...#S#...#S#
  ###################

  After instruction 17 (up):
  ###################
  #.#...#.....#.....#
  #.#.#.#.###.#.#####
  #...#.#.#.#@#.#@..#
  #.#####.#.#.#.#.#.#
  #..@.S#...#S#...#S#
  ###################

  After instruction 18 (right):
  ###################
  #.#...#.....#.....#
  #.#.#.#.###.#.#####
  #...#.#.#.#@#.#.@.#
  #.#####.#.#.#.#.#.#
  #...@S#...#S#...#S#
  ###################

  After instruction 19 (right):
  ###################
  #.#...#.....#.....#
  #.#.#.#.###.#.#####
  #...#.#.#.#@#.#..@#
  #.#####.#.#.#.#.#.#
  #....@#...#S#...#S#
  ###################

  After instruction 20 (down):
  ###################
  #.#...#.....#.....#
  #.#.#.#.###.#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#@#.#.#@#
  #....@#...#S#...#S#
  ###################

  After instruction 21 (down):
  ###################
  #.#...#.....#.....#
  #.#.#.#.###.#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#.#.#.#.#
  #....@#...#@#...#@#
  ###################
  ```

  In the second region of the example, the fewest instructions required to place
  all four robots in shelters is *`16`*; one way to do this is by broadcasting
  the instruction sequence `DDRRRRDDLLDRDRRR`.

  In the third region of the example, the fewest instructions required to place
  all three robots in shelters is *`34`*; one way to do this is by broadcasting
  the instruction sequence `RRRLDLLDDDDRRDDRRRRUULLLUURRRRDDDD`.

  Using broadcast mode, for each region, determine the minimum number of
  instructions required to move every robot in that region into its own shelter.
  *What do you get if you multiply these values together?*
  """

  alias __MODULE__.Parser

  @directions [{-1, 0}, {1, 0}, {0, -1}, {0, 1}]

  # Pairs of robots whose joint positions number more than this get no exact
  # table of their own; the search leans on single-robot distances instead.
  @max_pair_table 50_000

  defmodule Parser do
    @doc """
    Parses each blank-line separated region into its open tiles, robots and
    shelters.

        iex> parse("###\\n#@#\\n#S#\\n###")
        [%{open: MapSet.new([{1, 1}, {2, 1}]), robots: [{1, 1}], shelters: [{2, 1}]}]
    """
    def parse(input) do
      input
      |> String.split(~r/\n\s*\n/, trim: true)
      |> Enum.map(&parse_region/1)
    end

    defp parse_region(region) do
      tiles =
        for {line, r} <- region |> String.split("\n", trim: true) |> Enum.with_index(),
            {char, c} <- line |> String.to_charlist() |> Enum.with_index(),
            char != ?#,
            do: {{r, c}, char}

      %{
        open: MapSet.new(tiles, &elem(&1, 0)),
        robots: for({pos, ?@} <- tiles, do: pos),
        shelters: for({pos, ?S} <- tiles, do: pos)
      }
    end
  end

  def part_1(input) do
    input
    |> Parser.parse()
    |> Enum.map(&fewest_instructions/1)
    |> Enum.product()
  end

  def part_2(input) do
    input
    |> Parser.parse()
    |> Enum.map(&fewest_broadcasts/1)
    |> Enum.product()
  end

  @doc """
  The fewest instructions to shelter every robot, one robot at a time.

  Every robot has a walled-off maze of its own holding one shelter, so robots
  never meet: this is just each robot's distance to its shelter, summed.
  """
  def fewest_instructions(region) do
    region
    |> mazes()
    |> Enum.map(&elem(&1.to_go, &1.start))
    |> Enum.sum()
  end

  @doc """
  The fewest broadcast instructions that leave every robot in a shelter at once.

  Robots still never meet, but sharing every instruction ties them together,
  so this is A* over all robots' positions at once. The estimate of
  instructions still to go is the largest of some lower bounds, each the exact
  cost of sheltering only part of the group (a full solution shelters every
  part too):

    * for one robot, its distance to its shelter;
    * for a pair of robots, a table of the fewest instructions sheltering both
      together, for every pair of positions, when that table is small.
  """
  def fewest_broadcasts(region) do
    mazes = region |> mazes() |> List.to_tuple()
    start = mazes |> Tuple.to_list() |> Enum.map(& &1.start) |> List.to_tuple()
    goal = mazes |> Tuple.to_list() |> Enum.map(& &1.goal) |> List.to_tuple()
    estimate = estimator(mazes)

    h = estimate.(start)
    a_star(%{h => [{start, 0}]}, h, %{start => 0}, {goal, mazes, estimate})
  end

  # Each robot's maze: its cells numbered, where each of the four instructions
  # takes each cell (staying put against a wall), its start and shelter, and
  # every cell's distance to the shelter.
  defp mazes(%{open: open, robots: robots, shelters: shelters}) do
    Enum.map(robots, fn robot ->
      cells = open |> distances(robot) |> Map.keys() |> Enum.sort()
      index = cells |> Enum.with_index() |> Map.new()

      shelter =
        case Enum.filter(shelters, &is_map_key(index, &1)) do
          [shelter] -> shelter
          _ -> raise "expected each robot to have exactly one shelter in its maze"
        end

      moves =
        for {dr, dc} <- @directions do
          cells
          |> Enum.map(fn {r, c} = cell -> Map.get(index, {r + dr, c + dc}, index[cell]) end)
          |> List.to_tuple()
        end
        |> List.to_tuple()

      to_go = distances(open, shelter)

      %{
        start: index[robot],
        goal: index[shelter],
        moves: moves,
        size: length(cells),
        to_go: cells |> Enum.map(&Map.fetch!(to_go, &1)) |> List.to_tuple()
      }
    end)
  end

  defp distances(open, start), do: bfs(open, [start], %{start => 0})

  defp bfs(_open, [], dist), do: dist

  defp bfs(open, frontier, dist) do
    {next, dist} =
      for {r, c} = pos <- frontier,
          {dr, dc} <- @directions,
          step = {r + dr, c + dc},
          MapSet.member?(open, step),
          reduce: {[], dist} do
        {next, dist} when is_map_key(dist, step) -> {next, dist}
        {next, dist} -> {[step | next], Map.put(dist, step, dist[pos] + 1)}
      end

    bfs(open, next, dist)
  end

  defp estimator(mazes) do
    singles = for i <- 0..(tuple_size(mazes) - 1), do: {i, elem(mazes, i).to_go}

    pairs =
      for i <- 0..(tuple_size(mazes) - 2)//1,
          j <- (i + 1)..(tuple_size(mazes) - 1)//1,
          a = elem(mazes, i),
          b = elem(mazes, j),
          a.size * b.size <= @max_pair_table,
          do: {i, j, b.size, pair_distances(a, b)}

    fn state ->
      single =
        Enum.reduce(singles, 0, fn {i, to_go}, acc -> max(acc, elem(to_go, elem(state, i))) end)

      Enum.reduce_while(pairs, single, fn {i, j, width, table}, acc ->
        case elem(table, elem(state, i) * width + elem(state, j)) do
          nil -> {:halt, nil}
          dist -> {:cont, max(acc, dist)}
        end
      end)
    end
  end

  # The fewest instructions sheltering both robots together, from every pair
  # of positions (`a * b.size + b`, nil when impossible), by BFS backwards from
  # both sheltered.
  defp pair_distances(a, b) do
    from_a = sources(a)
    from_b = sources(b)
    goal = {a.goal, b.goal}

    dist = pair_bfs([goal], %{goal => 0}, from_a, from_b, 1)

    for x <- 0..(a.size - 1), y <- 0..(b.size - 1) do
      Map.get(dist, {x, y})
    end
    |> List.to_tuple()
  end

  # Per instruction, the cells that it moves onto each cell.
  defp sources(%{moves: moves, size: size}) do
    for dir <- 0..3, do: Enum.group_by(0..(size - 1), &elem(elem(moves, dir), &1))
  end

  defp pair_bfs([], dist, _from_a, _from_b, _n), do: dist

  defp pair_bfs(frontier, dist, from_a, from_b, n) do
    {next, dist} =
      for {x, y} <- frontier,
          dir <- 0..3,
          px <- Map.get(Enum.at(from_a, dir), x, []),
          py <- Map.get(Enum.at(from_b, dir), y, []),
          prev = {px, py},
          reduce: {[], dist} do
        {next, dist} when is_map_key(dist, prev) -> {next, dist}
        {next, dist} -> {[prev | next], Map.put(dist, prev, n)}
      end

    pair_bfs(next, dist, from_a, from_b, n + 1)
  end

  # Buckets of {state, steps} keyed by steps + estimate, searched in order.
  defp a_star(buckets, f, best, {goal, mazes, estimate} = ctx) do
    case buckets do
      %{^f => [{^goal, steps} | _]} ->
        steps

      %{^f => [{state, steps} | rest]} ->
        buckets = Map.put(buckets, f, rest)

        if best[state] < steps do
          a_star(buckets, f, best, ctx)
        else
          {buckets, best} =
            for dir <- 0..3, next = move(mazes, state, dir), reduce: {buckets, best} do
              {buckets, best} ->
                with true <- Map.get(best, next, :infinity) > steps + 1,
                     h when h != nil <- estimate.(next) do
                  entry = {next, steps + 1}

                  {Map.update(buckets, steps + 1 + h, [entry], &[entry | &1]),
                   Map.put(best, next, steps + 1)}
                else
                  _ -> {buckets, best}
                end
            end

          a_star(buckets, f, best, ctx)
        end

      _ when map_size(buckets) == 0 ->
        raise "the robots can never all be sheltered at once"

      _ ->
        a_star(Map.delete(buckets, f), f + 1, best, ctx)
    end
  end

  defp move(mazes, state, dir) do
    for i <- 0..(tuple_size(state) - 1) do
      elem(elem(elem(mazes, i).moves, dir), elem(state, i))
    end
    |> List.to_tuple()
  end
end
