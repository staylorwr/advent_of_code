defmodule Aoc.Year2026.Day07.LavaFlows do
  alias __MODULE__.{Parser, Q}

  defmodule Parser do
    @doc """
    Parses each instruction into a linear equation `{coefficients, {x, y}}`
    meaning `sum(coef * location) = {x, y}`. Locations can be described more
    than once, and every description is a constraint, so this is a list.

        iex> parse("A is at 1,2\\nB is -2,+8 from A\\nC is between A and B")
        [
          {%{"A" => 1}, {1, 2}},
          {%{"B" => 1, "A" => -1}, {-2, 8}},
          {%{"C" => 2, "A" => -1, "B" => -1}, {0, 0}}
        ]
    """
    def parse(input) do
      input
      |> String.split("\n", trim: true)
      |> Enum.map(&parse_line/1)
    end

    defp parse_line(line) do
      case String.split(line, " ") do
        [name, "is", "at", coords] -> {%{name => 1}, coords(coords)}
        [name, "is", "between", a, "and", b] -> {combine([{name, 2}, {a, -1}, {b, -1}]), {0, 0}}
        [name, "is", delta, "from", base] -> {combine([{name, 1}, {base, -1}]), coords(delta)}
      end
    end

    defp combine(terms) do
      terms
      |> Enum.reduce(%{}, fn {name, c}, acc -> Map.update(acc, name, c, &(&1 + c)) end)
      |> Map.reject(fn {_, c} -> c == 0 end)
    end

    defp coords(text) do
      [x, y] = text |> String.split(",") |> Enum.map(&String.to_integer/1)
      {x, y}
    end
  end

  def part_1(input), do: input |> Parser.parse() |> locate("SHOVEL")

  def part_2(input), do: input |> Parser.parse() |> locate("X")

  @doc """
  Solves the equations and formats the named location's coordinates.

      iex> "A is at 1,1\\nB is between A and C\\nC is at 4,2\\nD is at 2,1"
      ...> |> Aoc.Year2026.Day07.LavaFlows.Parser.parse()
      ...> |> locate("B")
      "5/2,3/2"
  """
  def locate(equations, name) do
    {coefs, {x, y}} = equations |> solve() |> Map.fetch!(name)
    if coefs != %{}, do: raise("#{name} is underdetermined: #{inspect(coefs)}")
    "#{Q.format(x)},#{Q.format(y)}"
  end

  @doc """
  Gaussian elimination by substitution. Returns each solved location as an
  affine expression `{coefficients, {x, y}}` over the still-free locations;
  a location is pinned down when its coefficients are empty.

  `uses` indexes each free location to the solved locations whose expressions
  mention it, so solving one only rewrites the expressions that depend on it.
  """
  def solve(equations) do
    {solved, _uses} =
      Enum.reduce(equations, {%{}, %{}}, fn {coefs, {x, y}}, {solved, uses} ->
        {coefs, rhs} =
          substitute(
            {Map.new(coefs, fn {v, c} -> {v, Q.new(c)} end), {Q.new(x), Q.new(y)}},
            solved
          )

        case Enum.at(coefs, 0) do
          nil ->
            if rhs != {Q.new(0), Q.new(0)}, do: raise("inconsistent instructions")
            {solved, uses}

          {var, c} ->
            inv = Q.inverse(c)

            others =
              coefs |> Map.delete(var) |> Map.new(fn {v, k} -> {v, Q.neg(Q.mul(k, inv))} end)

            expr = {others, scale(rhs, inv)}
            {dependents, uses} = Map.pop(uses, var, MapSet.new())

            Enum.reduce([var | MapSet.to_list(dependents)], {solved, uses}, fn d,
                                                                               {solved, uses} ->
              {ecoefs, _} = e = if d == var, do: expr, else: replace(solved[d], var, expr)

              uses =
                Enum.reduce(ecoefs, uses, fn {w, _}, u ->
                  Map.update(u, w, MapSet.new([d]), &MapSet.put(&1, d))
                end)

              {Map.put(solved, d, e), uses}
            end)
        end
      end)

    solved
  end

  # Rewrites `lhs = rhs` so its left side only mentions free locations.
  defp substitute({coefs, rhs}, solved) do
    Enum.reduce(coefs, {coefs, rhs}, fn {v, _}, {cs, r} ->
      case {solved, cs} do
        {%{^v => {ecoefs, econst}}, %{^v => c}} ->
          cs = cs |> Map.delete(v) |> add_terms(ecoefs, c)
          {cs, sub(r, scale(econst, c))}

        _ ->
          {cs, r}
      end
    end)
  end

  # Substitutes `var = expr` into an affine expression.
  defp replace({coefs, const} = e, var, {ecoefs, econst}) do
    case coefs do
      %{^var => c} ->
        {coefs |> Map.delete(var) |> add_terms(ecoefs, c), add(const, scale(econst, c))}

      _ ->
        e
    end
  end

  defp add_terms(coefs, terms, factor) do
    Enum.reduce(terms, coefs, fn {v, k}, acc ->
      sum = Q.add(Map.get(acc, v, Q.new(0)), Q.mul(k, factor))
      if Q.zero?(sum), do: Map.delete(acc, v), else: Map.put(acc, v, sum)
    end)
  end

  defp scale({x, y}, k), do: {Q.mul(x, k), Q.mul(y, k)}
  defp add({a, b}, {c, d}), do: {Q.add(a, c), Q.add(b, d)}
  defp sub({a, b}, {c, d}), do: {Q.add(a, Q.neg(c)), Q.add(b, Q.neg(d))}

  defmodule Q do
    @moduledoc "Minimal exact rationals as normalized `{numerator, denominator}`."

    def new(n, d \\ 1) do
      g = Integer.gcd(n, d)
      g = if d < 0, do: -g, else: g
      {div(n, g), div(d, g)}
    end

    def add({a, b}, {c, d}), do: new(a * d + c * b, b * d)
    def mul({a, b}, {c, d}), do: new(a * c, b * d)
    def inverse({a, b}), do: new(b, a)
    def neg({a, b}), do: {-a, b}
    def zero?({a, _}), do: a == 0

    def format({n, 1}), do: Integer.to_string(n)
    def format({n, d}), do: "#{n}/#{d}"
  end
end
