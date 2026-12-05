defmodule Aoc.Year2025.Day11.Reactor do
  alias __MODULE__.Parser

  defmodule Parser do
    @doc "Returns a map of device => list of devices its outputs feed."
    def parse(input) do
      input
      |> String.split("\n", trim: true)
      |> Map.new(fn line ->
        [device, outputs] = String.split(line, ": ")
        {device, String.split(outputs, " ", trim: true)}
      end)
    end
  end

  def part_1(input) do
    input
    |> Parser.parse()
    |> count_paths("you", "out")
  end

  def part_2(input) do
    graph = Parser.parse(input)

    # In a DAG at most one visiting order is possible, so summing both orders
    # (each a product of independent segment counts) counts every path once.
    for [a, b] <- [["dac", "fft"], ["fft", "dac"]], reduce: 0 do
      total ->
        total +
          count_paths(graph, "svr", a) * count_paths(graph, a, b) * count_paths(graph, b, "out")
    end
  end

  @doc """
  Number of distinct paths from `from` to `to`, memoised per device. Assumes the
  graph is acyclic (otherwise the count would be infinite).
  """
  def count_paths(graph, from, to) do
    {count, _memo} = count_paths(graph, from, to, %{})
    count
  end

  defp count_paths(_graph, to, to, memo), do: {1, memo}

  defp count_paths(graph, from, to, memo) do
    case memo do
      %{^from => count} ->
        {count, memo}

      _ ->
        {count, memo} =
          graph
          |> Map.get(from, [])
          |> Enum.reduce({0, memo}, fn next, {total, memo} ->
            {count, memo} = count_paths(graph, next, to, memo)
            {total + count, memo}
          end)

        {count, Map.put(memo, from, count)}
    end
  end
end
