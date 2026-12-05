defmodule Aoc.Year2025.Day12.ChristmasTreeFarm do
  alias __MODULE__.Parser

  defmodule Parser do
    @doc """
    Returns {shapes, regions}: shapes is a list of MapSets of {x, y} cells (by
    index), regions is a list of {width, height, [count per shape]}.
    """
    def parse(input) do
      {region_lines, shape_blocks} =
        input
        |> String.split("\n\n", trim: true)
        |> List.pop_at(-1)

      {Enum.map(shape_blocks, &parse_shape/1), parse_regions(region_lines)}
    end

    defp parse_shape(block) do
      [_index | rows] = String.split(block, "\n", trim: true)

      for {row, y} <- Enum.with_index(rows),
          {"#", x} <- row |> String.graphemes() |> Enum.with_index(),
          into: MapSet.new(),
          do: {x, y}
    end

    defp parse_regions(lines) do
      lines
      |> String.split("\n", trim: true)
      |> Enum.map(fn line ->
        [size, counts] = String.split(line, ": ")
        [w, h] = size |> String.split("x") |> Enum.map(&String.to_integer/1)
        {w, h, counts |> String.split(" ", trim: true) |> Enum.map(&String.to_integer/1)}
      end)
    end
  end

  def part_1(input) do
    {shapes, regions} = Parser.parse(input)
    Enum.count(regions, &fits?(&1, shapes))
  end

  def part_2(input) do
    input
    |> Parser.parse()
  end

  @doc """
  Cheap bounds that settle most regions without searching:

    * `:impossible` - the presents' cells exceed the region's area
    * `:trivial` - every present fits in its own 3x3 box, side by side
    * `:search` - neither bound decides it
  """
  def classify({w, h, counts}, shapes) do
    cells =
      counts |> Enum.zip(shapes) |> Enum.map(fn {n, s} -> n * MapSet.size(s) end) |> Enum.sum()

    cond do
      cells > w * h -> :impossible
      div(w, 3) * div(h, 3) >= Enum.sum(counts) -> :trivial
      true -> :search
    end
  end

  defp fits?(region, shapes) do
    case classify(region, shapes) do
      :impossible -> false
      :trivial -> true
      :search -> pack?(region, shapes)
    end
  end

  import Bitwise

  # Backtracking packer for regions the bounds can't decide, filling the region
  # cell by cell (bit y * w + x) rather than present by present. The first
  # undecided cell is either covered by a remaining present anchored there (the
  # cell is that placement's lowest bit) or deliberately left empty. Only
  # `area - present cells` cells can ever be left empty, so any branch that
  # wastes more is cut immediately. Remaining presents are counts per shape, so
  # identical copies are never permuted.
  #
  # Everything before `cell` is settled, so the future depends only on
  # {cell, occupied bits from cell onward, remaining counts} (slack follows from
  # those). Different arrangements often reach the same state, so failed states
  # are remembered and never re-explored.
  defp pack?({w, h, counts}, shapes) do
    # Presents rotate freely, so the region can be transposed. Keeping the
    # region narrow keeps the frontier (and so the number of distinct states)
    # small, which is what makes the memo pay off.
    {w, h} = {min(w, h), max(w, h)}

    anchored = shapes |> Enum.map(&anchored_placements(&1, w, h)) |> List.to_tuple()

    needed =
      counts |> Enum.zip(shapes) |> Enum.map(fn {n, s} -> n * MapSet.size(s) end) |> Enum.sum()

    search = %{area: w * h, anchored: anchored}
    state = {0, 0, List.to_tuple(counts), Enum.sum(counts), w * h - needed}

    {fits, _failed} = fill(state, search, MapSet.new())
    fits
  end

  defp fill({_cell, _occupied, _counts, 0 = _left, _slack}, _search, failed), do: {true, failed}
  defp fill({area, _, _, _, _}, %{area: area}, failed), do: {false, failed}

  defp fill({cell, occupied, counts, left, slack} = state, search, failed) do
    key = {cell, occupied >>> cell, counts}

    cond do
      (occupied >>> cell &&& 1) == 1 ->
        fill({cell + 1, occupied, counts, left, slack}, search, failed)

      MapSet.member?(failed, key) ->
        {false, failed}

      true ->
        {fits, failed} =
          state
          |> next_states(search.anchored)
          |> Enum.reduce_while({false, failed}, fn next, {false, failed} ->
            case fill(next, search, failed) do
              {true, failed} -> {:halt, {true, failed}}
              {false, failed} -> {:cont, {false, failed}}
            end
          end)

        {fits, if(fits, do: failed, else: MapSet.put(failed, key))}
    end
  end

  # Cover `cell` with any remaining present anchored there, or (if slack
  # allows) leave it empty for good. Lazy, so later options aren't built once
  # an earlier one succeeds.
  defp next_states({cell, occupied, counts, left, slack}, anchored) do
    covers =
      0..(tuple_size(counts) - 1)
      |> Stream.filter(&(elem(counts, &1) > 0))
      |> Stream.flat_map(fn shape ->
        anchored
        |> elem(shape)
        |> Map.get(cell, [])
        |> Stream.filter(&((&1 &&& occupied) == 0))
        |> Stream.map(fn mask ->
          {cell + 1, occupied ||| mask, put_elem(counts, shape, elem(counts, shape) - 1),
           left - 1, slack}
        end)
      end)

    skip = if slack > 0, do: [{cell + 1, occupied, counts, left, slack - 1}], else: []
    Stream.concat(covers, skip)
  end

  # Placements grouped by their lowest set bit (the first cell they cover).
  defp anchored_placements(shape, w, h) do
    shape
    |> placements(w, h)
    |> Enum.group_by(&lowest_bit/1)
  end

  # Integer-only (regions can be thousands of bits, beyond float range).
  defp lowest_bit(mask, i \\ 0)
  defp lowest_bit(mask, i) when (mask &&& 1) == 1, do: i
  defp lowest_bit(mask, i), do: lowest_bit(mask >>> 1, i + 1)

  # Every distinct rotation/flip of a shape at every in-bounds offset, as bitmasks.
  defp placements(shape, w, h) do
    for orientation <- orientations(shape),
        {max_x, max_y} = extent(orientation),
        dy <- 0..(h - 1 - max_y)//1,
        dx <- 0..(w - 1 - max_x)//1 do
      Enum.reduce(orientation, 0, fn {x, y}, mask -> mask ||| 1 <<< ((y + dy) * w + x + dx) end)
    end
  end

  defp orientations(shape) do
    rotations = Stream.iterate(shape, &transform(&1, fn {x, y} -> {-y, x} end)) |> Enum.take(4)
    flipped = Enum.map(rotations, &transform(&1, fn {x, y} -> {-x, y} end))
    Enum.uniq(rotations ++ flipped)
  end

  # Applies a point transform, then shifts the shape back to the origin.
  defp transform(shape, fun) do
    moved = Enum.map(shape, fun)

    {min_x, min_y} =
      {moved |> Enum.map(&elem(&1, 0)) |> Enum.min(),
       moved |> Enum.map(&elem(&1, 1)) |> Enum.min()}

    MapSet.new(moved, fn {x, y} -> {x - min_x, y - min_y} end)
  end

  defp extent(shape) do
    {shape |> Enum.map(&elem(&1, 0)) |> Enum.max(), shape |> Enum.map(&elem(&1, 1)) |> Enum.max()}
  end
end
