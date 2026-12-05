defmodule Aoc.Year2025.Day08.Playground do
  alias __MODULE__.Parser

  defmodule Parser do
    def parse(input) do
      input
      |> String.split("\n", trim: true)
      |> Enum.map(fn line ->
        line |> String.split(",") |> Enum.map(&String.to_integer/1) |> List.to_tuple()
      end)
    end
  end

  def part_1(input, connections \\ 1000) do
    boxes = Parser.parse(input)

    boxes
    |> closest_pairs()
    |> Enum.take(connections)
    |> Enum.reduce(new_circuits(boxes), fn {a, b}, circuits -> union(circuits, a, b) end)
    |> circuit_sizes()
    |> Enum.sort(:desc)
    |> Enum.take(3)
    |> Enum.product()
  end

  def part_2(input) do
    boxes = Parser.parse(input)

    boxes
    |> closest_pairs()
    |> Enum.reduce_while({new_circuits(boxes), length(boxes)}, fn {a, b}, {circuits, count} ->
      root_a = find(circuits, a)
      root_b = find(circuits, b)

      cond do
        root_a == root_b -> {:cont, {circuits, count}}
        count == 2 -> {:halt, elem(a, 0) * elem(b, 0)}
        true -> {:cont, {Map.put(circuits, root_a, root_b), count - 1}}
      end
    end)
  end

  # All pairs of boxes, nearest first (squared distance is enough to order them).
  defp closest_pairs(boxes) do
    indexed = Enum.with_index(boxes)

    for {a, i} <- indexed, {b, j} <- indexed, i < j do
      {distance_squared(a, b), a, b}
    end
    |> Enum.sort()
    |> Enum.map(fn {_d, a, b} -> {a, b} end)
  end

  defp distance_squared({x1, y1, z1}, {x2, y2, z2}) do
    (x1 - x2) ** 2 + (y1 - y2) ** 2 + (z1 - z2) ** 2
  end

  # Union-find over a map of box => parent box.
  defp new_circuits(boxes), do: Map.new(boxes, &{&1, &1})

  defp find(circuits, box) do
    case Map.fetch!(circuits, box) do
      ^box -> box
      parent -> find(circuits, parent)
    end
  end

  defp union(circuits, a, b) do
    root_a = find(circuits, a)
    root_b = find(circuits, b)
    if root_a == root_b, do: circuits, else: Map.put(circuits, root_a, root_b)
  end

  defp circuit_sizes(circuits) do
    circuits
    |> Map.keys()
    |> Enum.frequencies_by(&find(circuits, &1))
    |> Map.values()
  end
end
