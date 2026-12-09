defmodule Aoc.Year2026.Day09.PeacefulParlor do
  import Bitwise
  alias __MODULE__.{LoopSolver, Parser}

  defmodule Parser do
    @doc """
    Parses the board into `{row, col} => shape mask`; obstructions are left
    out, and a damaged trace could be any shape (bits for `|-F7LJ`).

        iex> parse("#.\\nF|")
        %{{0, 1} => 0b111111, {1, 0} => 0b000100, {1, 1} => 0b000001}
    """
    def parse(input) do
      bits = %{?| => 1, ?- => 2, ?F => 4, ?7 => 8, ?L => 16, ?J => 32}

      for {line, r} <- input |> String.split("\n", trim: true) |> Enum.with_index(),
          {char, c} <- line |> String.to_charlist() |> Enum.with_index(),
          char != ?#,
          into: %{} do
        {{r, c}, Map.get(bits, char, 0b111111)}
      end
    end
  end

  @shapes [
    {?|, [:n, :s]},
    {?-, [:w, :e]},
    {?F, [:s, :e]},
    {?7, [:s, :w]},
    {?L, [:n, :e]},
    {?J, [:n, :w]}
  ]
  @costs %{?| => 2, ?- => 3, ?F => 5, ?7 => 7, ?L => 11, ?J => 13}
  @steps %{n: {-1, 0}, s: {1, 0}, w: {0, -1}, e: {0, 1}}
  @opposite %{n: :s, s: :n, w: :e, e: :w}

  # Each cell's possible shapes are a 6-bit mask, one bit per shape.
  @all 0b111111
  @bit @shapes |> Enum.with_index() |> Map.new(fn {{shape, _}, i} -> {shape, 1 <<< i} end)
  @shape_at Map.new(@bit, fn {shape, bit} -> {bit, shape} end)
  @shape_of Map.new(@shapes, fn {shape, dirs} ->
              {dirs |> Enum.map(&@steps[&1]) |> Enum.sort(), shape}
            end)

  # Per direction: the step, the shapes connecting that way, and the shapes
  # connecting back from the neighbour there.
  @rules (for {dir, step} <- @steps do
            toward = fn d ->
              Enum.reduce(@shapes, 0, fn {shape, dirs}, acc ->
                if d in dirs, do: acc ||| @bit[shape], else: acc
              end)
            end

            {step, toward.(dir), toward.(@opposite[dir])}
          end)

  def part_1(input) do
    input
    |> Parser.parse()
    |> deduce()
    |> print_time()
  end

  def part_2(input) do
    input
    |> Parser.parse()
    |> Map.new(fn {pos, mask} ->
      case @shape_at[mask] do
        nil -> {pos, nil}
        shape -> {pos, shape |> dirs_of() |> Enum.map(&@steps[&1])}
      end
    end)
    |> LoopSolver.solve()
    |> Map.new(fn {{r, c} = pos, links} ->
      dirs = links |> Enum.map(fn {lr, lc} -> {lr - r, lc - c} end) |> Enum.sort()
      {pos, @bit[@shape_of[dirs]]}
    end)
    |> print_time()
  end

  @doc """
  Narrows every cell to the shapes that its neighbours still allow, until
  nothing changes. In each direction a cell must connect if the neighbour
  there must connect back, may connect if the neighbour may, and must not
  if the neighbour can't (walls and the edge never connect).
  """
  def deduce(board), do: propagate(board, Map.keys(board))

  @doc """
  Sums `base cost * (1 + row + 1000 * col)` over every cell whose shape is known.
  """
  def print_time(board) do
    for {{r, c}, mask} <- board, shape = @shape_at[mask], reduce: 0 do
      acc -> acc + @costs[shape] * (1 + r + 1000 * c)
    end
  end

  defp propagate(board, []), do: board

  defp propagate(board, [pos | queue]) do
    mask = Map.fetch!(board, pos)
    narrowed = mask &&& allowed(board, pos)

    if narrowed == mask do
      propagate(board, queue)
    else
      neighbours = for {step, _, _} <- @rules, n = move(pos, step), is_map_key(board, n), do: n
      propagate(Map.put(board, pos, narrowed), neighbours ++ queue)
    end
  end

  defp allowed(board, pos) do
    Enum.reduce(@rules, @all, fn {step, out, back}, acc ->
      case Map.get(board, move(pos, step), 0) do
        n when (n &&& back) == 0 -> acc &&& bnot(out)
        n when (n &&& bnot(back)) == 0 -> acc &&& out
        _ -> acc
      end
    end)
  end

  defp move({r, c}, {dr, dc}), do: {r + dr, c + dc}

  defp dirs_of(shape), do: @shapes |> List.keyfind!(shape, 0) |> elem(1)

  defmodule LoopSolver do
    @moduledoc """
    Finds the single closed loop through every cell of a board.

    Each edge between neighbouring cells is `:yes` (on the loop), `:no`, or
    unknown. Rules:

      * every cell uses exactly two edges;
      * no edge may close a loop unless it is the last edge of the full circuit.
        `ends` maps each end of a partial path to its other end, so closing a
        loop is spotted in O(1), and when two path ends are neighbours the edge
        between them is ruled out.

    When the rules stall, an edge at a path end is guessed and the search backtracks.
    """

    @steps [{-1, 0}, {1, 0}, {0, -1}, {0, 1}]

    @doc """
    `cells` maps each position to the list of directions it must connect
    (`nil` when unknown). Returns a map of position => connected neighbours.
    """
    def solve(cells) do
      nbrs =
        Map.new(cells, fn {{r, c} = p, _} ->
          {p, for({dr, dc} <- @steps, n = {r + dr, c + dc}, Map.has_key?(cells, n), do: n)}
        end)

      state = %{edges: %{}, deg: %{}, ends: %{}, yes: 0, n: map_size(cells), nbrs: nbrs}

      fixed =
        for {{r, c} = p, dirs} <- cells, dirs != nil, {dr, dc} <- @steps do
          n = {r + dr, c + dc}
          {p, n, if({dr, dc} in dirs, do: :yes, else: :no)}
        end

      with {:ok, state} <- set_all(state, fixed),
           {:ok, state} <- propagate(state, Map.keys(cells)),
           {:ok, state} <- search(state) do
        Map.new(nbrs, fn {p, ns} ->
          {p, Enum.filter(ns, &(Map.get(state.edges, key(p, &1)) == :yes))}
        end)
      else
        _ -> raise "no single loop covers the board"
      end
    end

    defp set_all(state, []), do: {:ok, state}

    defp set_all(state, [{p, n, val} | rest]) do
      cond do
        Map.has_key?(state.nbrs, n) ->
          case set(state, p, n, val) do
            {:ok, state, _} -> set_all(state, rest)
            :error -> :error
          end

        val == :yes ->
          :error

        true ->
          set_all(state, rest)
      end
    end

    defp search(%{yes: yes, n: n} = state) when yes == n, do: {:ok, state}

    defp search(state) do
      case pick(state) do
        nil ->
          :error

        {a, b} ->
          with {:error, _} <- attempt(state, a, b, :yes),
               {:error, _} <- attempt(state, a, b, :no),
               do: :error
      end
    end

    defp attempt(state, a, b, val) do
      with {:ok, state, touched} <- set(state, a, b, val),
           {:ok, state} <- propagate(state, touched),
           {:ok, state} <- search(state) do
        {:ok, state}
      else
        _ -> {:error, val}
      end
    end

    # An unknown edge at the path end with the fewest unknown edges.
    defp pick(state) do
      state.ends
      |> Map.keys()
      |> Enum.map(fn p -> {p, unknown(state, p)} end)
      |> Enum.reject(fn {_, us} -> us == [] end)
      |> Enum.min_by(fn {_, us} -> length(us) end, fn -> nil end)
      |> case do
        {p, [n | _]} -> {p, n}
        nil -> fallback(state)
      end
    end

    defp fallback(state) do
      Enum.find_value(state.nbrs, fn {p, _} ->
        case unknown(state, p) do
          [n | _] -> {p, n}
          [] -> nil
        end
      end)
    end

    defp unknown(%{nbrs: nbrs, edges: edges}, p) do
      for n <- Map.fetch!(nbrs, p), not is_map_key(edges, key(p, n)), do: n
    end

    defp propagate(state, []), do: {:ok, state}

    defp propagate(state, [p | queue]) do
      deg = Map.get(state.deg, p, 0)
      unk = unknown(state, p)

      cond do
        deg > 2 or deg + length(unk) < 2 -> :error
        unk == [] -> propagate(state, queue)
        deg == 2 -> force(state, p, unk, :no, queue)
        deg + length(unk) == 2 -> force(state, p, unk, :yes, queue)
        true -> propagate(state, queue)
      end
    end

    defp force(state, p, ns, val, queue) do
      Enum.reduce_while(ns, {:ok, state, queue}, fn n, {:ok, st, q} ->
        case set(st, p, n, val) do
          {:ok, st, touched} -> {:cont, {:ok, st, touched ++ q}}
          :error -> {:halt, :error}
        end
      end)
      |> case do
        {:ok, state, queue} -> propagate(state, queue)
        :error -> :error
      end
    end

    defp key(a, b) when a < b, do: {a, b}
    defp key(a, b), do: {b, a}

    defp set(state, a, b, val) do
      k = key(a, b)

      case Map.get(state.edges, k) do
        ^val -> {:ok, state, []}
        nil when val == :no -> {:ok, %{state | edges: Map.put(state.edges, k, :no)}, [a, b]}
        nil -> join(state, a, b, k)
        _ -> :error
      end
    end

    defp join(state, a, b, k) do
      da = Map.get(state.deg, a, 0)
      db = Map.get(state.deg, b, 0)
      ea = Map.get(state.ends, a, a)
      eb = Map.get(state.ends, b, b)
      yes = state.yes + 1

      cond do
        da >= 2 or db >= 2 ->
          :error

        ea == b ->
          if yes == state.n do
            state = %{state | edges: Map.put(state.edges, k, :yes), yes: yes}
            state = %{state | deg: state.deg |> Map.put(a, 2) |> Map.put(b, 2), ends: %{}}
            {:ok, state, [a, b]}
          else
            :error
          end

        true ->
          ends =
            state.ends |> Map.delete(a) |> Map.delete(b) |> Map.put(ea, eb) |> Map.put(eb, ea)

          state = %{
            state
            | edges: Map.put(state.edges, k, :yes),
              deg: state.deg |> Map.put(a, da + 1) |> Map.put(b, db + 1),
              ends: ends,
              yes: yes
          }

          # Joining the path's two ends would close a loop early.
          if yes + 1 < state.n and key(ea, eb) != k and eb in Map.fetch!(state.nbrs, ea) do
            case set(state, ea, eb, :no) do
              {:ok, state, touched} -> {:ok, state, [a, b | touched]}
              :error -> :error
            end
          else
            {:ok, state, [a, b]}
          end
      end
    end
  end
end
