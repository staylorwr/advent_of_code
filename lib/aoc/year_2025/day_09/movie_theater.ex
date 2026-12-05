defmodule Aoc.Year2025.Day09.MovieTheater do
  alias __MODULE__.Parser

  defmodule Parser do
    def parse(input) do
      input
      |> String.split("\n", trim: true)
      |> Enum.map(fn line ->
        [x, y] = line |> String.split(",") |> Enum.map(&String.to_integer/1)
        {x, y}
      end)
    end
  end

  def part_1(input) do
    tiles = Parser.parse(input)

    for {a, i} <- Enum.with_index(tiles), b <- Enum.drop(tiles, i + 1), reduce: 0 do
      best -> max(best, area(a, b))
    end
  end

  def part_2(input) do
    tiles = Parser.parse(input)
    {cx, cy} = {compress(tiles, &elem(&1, 0)), compress(tiles, &elem(&1, 1))}
    {width, height} = {2 * map_size(cx) + 1, 2 * map_size(cy) + 1}

    loop = tiles |> Enum.map(fn {x, y} -> {cx[x], cy[y]} end) |> draw_loop()
    outside_counts = loop |> flood_outside(width, height) |> prefix_sums(width, height)

    for {{x1, y1} = a, i} <- Enum.with_index(tiles),
        {x2, y2} = b <- Enum.drop(tiles, i + 1),
        area = area(a, b),
        outside_cells(outside_counts, cx[x1], cy[y1], cx[x2], cy[y2]) == 0,
        reduce: 0 do
      best -> max(best, area)
    end
  end

  # Coordinate compression: each distinct value gets an odd index, leaving even
  # indices for the (possibly empty) runs of tiles between them and a border of
  # padding at index 0 and at the far edge for the flood fill to start from.
  defp compress(tiles, coord) do
    tiles
    |> Enum.map(coord)
    |> Enum.uniq()
    |> Enum.sort()
    |> Enum.with_index(fn value, i -> {value, 2 * i + 1} end)
    |> Map.new()
  end

  # Cells covered by the red/green boundary, wrapping last tile back to first.
  defp draw_loop([first | _] = corners) do
    corners
    |> Enum.zip(tl(corners) ++ [first])
    |> Enum.flat_map(fn {{x1, y1}, {x2, y2}} ->
      for x <- min(x1, x2)..max(x1, x2), y <- min(y1, y2)..max(y1, y2), do: {x, y}
    end)
    |> MapSet.new()
  end

  defp flood_outside(loop, width, height) do
    flood([{0, 0}], MapSet.new([{0, 0}]), loop, width, height)
  end

  defp flood([], seen, _loop, _width, _height), do: seen

  defp flood([{x, y} | queue], seen, loop, width, height) do
    next =
      for {nx, ny} <- [{x + 1, y}, {x - 1, y}, {x, y + 1}, {x, y - 1}],
          nx in 0..(width - 1) and ny in 0..(height - 1),
          not MapSet.member?(seen, {nx, ny}) and not MapSet.member?(loop, {nx, ny}),
          do: {nx, ny}

    flood(next ++ queue, Enum.into(next, seen), loop, width, height)
  end

  # counts[{x, y}] = number of outside cells in the box from {0, 0} to {x, y}.
  defp prefix_sums(outside, width, height) do
    for y <- 0..(height - 1), x <- 0..(width - 1), reduce: %{} do
      counts ->
        here = if MapSet.member?(outside, {x, y}), do: 1, else: 0

        total =
          here + Map.get(counts, {x - 1, y}, 0) + Map.get(counts, {x, y - 1}, 0) -
            Map.get(counts, {x - 1, y - 1}, 0)

        Map.put(counts, {x, y}, total)
    end
  end

  defp outside_cells(counts, xa, ya, xb, yb) do
    {x1, x2} = Enum.min_max([xa, xb])
    {y1, y2} = Enum.min_max([ya, yb])
    get = &Map.get(counts, {&1, &2}, 0)
    get.(x2, y2) - get.(x1 - 1, y2) - get.(x2, y1 - 1) + get.(x1 - 1, y1 - 1)
  end

  # Tiles are inclusive on both ends, so a rectangle between columns 2 and 11 is 10 wide.
  defp area({x1, y1}, {x2, y2}), do: (abs(x1 - x2) + 1) * (abs(y1 - y2) + 1)
end
