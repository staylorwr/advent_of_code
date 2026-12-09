defmodule Aoc.Year2026.Day08.WordPass do
  alias __MODULE__.Parser

  defmodule Parser do
    @doc """
    Parses the seed and password parameters.

        iex> parse("Seed: abcde\\nPassword start: 60\\nPassword length: 8")
        {"abcde", 60, 8}
    """
    def parse(input) do
      [seed, start, length] =
        input
        |> String.split("\n", trim: true)
        |> Enum.map(fn line -> line |> String.split(": ") |> List.last() |> String.trim() end)

      {seed, String.to_integer(start), String.to_integer(length)}
    end
  end

  def part_1(input) do
    {seed, start, length} = Parser.parse(input)
    password(seed, start, length)
  end

  def part_2(input) do
    {seed, start, length} = Parser.parse(input)
    password(seed, start + 100_000_000_000_000, length)
  end

  def password(seed, start, length) do
    for p <- start..(start + length - 1), into: "", do: letter_at(seed, p)
  end

  @doc """
  The letter at 1-indexed position `p` of the fully extended string.

  After step `k` the string has `size(seed) + k(k+1)/2` letters, and step `k`
  appended the letters at positions `2k-1, 2k-2, ..., k`, so its `j`th appended
  letter is a copy of position `2k - j`. Following copies back lands in the seed.

      iex> for p <- 1..15, into: "", do: letter_at("abcde", p)
      "abcdeacbedccaed"
  """
  def letter_at(seed, p) when p <= byte_size(seed), do: binary_part(seed, p - 1, 1)

  def letter_at(seed, p) do
    s = byte_size(seed)
    k = step_containing(s, p)
    j = p - (s + div((k - 1) * k, 2))
    letter_at(seed, 2 * k - j)
  end

  # Smallest k with s + k(k+1)/2 >= p.
  defp step_containing(s, p) do
    guess = trunc(:math.sqrt(2 * (p - s)))
    guess |> max(1) |> adjust(s, p)
  end

  defp adjust(k, s, p) do
    cond do
      s + div(k * (k + 1), 2) < p -> adjust(k + 1, s, p)
      k > 1 and s + div((k - 1) * k, 2) >= p -> adjust(k - 1, s, p)
      true -> k
    end
  end
end
