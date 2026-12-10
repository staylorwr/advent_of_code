defmodule Aoc.DayGenerator do
  @moduledoc """
  Helper for generating a day's skeleton from the body of the problem's page
  """

  def generate(day, year, body) do
    {day, year, body}
    |> check_if_already_exists()
    |> generate_day_file()
    |> generate_test()
    |> generate_input()
  end

  defp check_if_already_exists({day, year, body}) do
    with false <- folder_exists?(day, year) do
      Mix.shell().info("No files exist yet of Day #{day} of Year #{year}")
      {day, year, body}
    else
      true -> handle_files_exist({day, year, body})
    end
  end

  @continue "Files exist for this problem.  Do you want to overwrite them?"

  def handle_files_exist({_day, _year, body} = args) do
    existing = read_day_file(args)

    cond do
      not String.contains?(existing, "@moduledoc") ->
        Mix.shell().info("Adding the puzzle to the docs")
        write_day_file(args, add_moduledoc(existing, module_docs_from_body(body)))
        false

      not String.contains?(existing, "## --- Part Two ---") and body_contains_part_two?(body) ->
        Mix.shell().info("Adding part two to the docs")
        write_day_file(args, find_and_append_moduledocs(existing, part_2_docs_from_body(body)))
        false

      Mix.shell().yes?(@continue) ->
        args

      true ->
        false
    end
  end

  defp read_day_file({day, year, body}) do
    title = title_from_body(body)
    file_name = title |> String.replace(" ", "_") |> String.downcase()

    "#{file_folder(day, year)}/#{file_name}.ex"
    |> File.read!()
  end

  defp write_day_file({day, year, body}, content) do
    title = title_from_body(body)
    file_name = title |> String.replace(" ", "_") |> String.downcase()
    File.write!("#{file_folder(day, year)}/#{file_name}.ex", content)
  end

  defp body_contains_part_two?(body) do
    body
    |> Floki.parse_document!()
    |> Floki.find(".day-desc #part2")
    |> Enum.any?()
  end

  defp generate_day_file({day, year, body}) do
    title = title_from_body(body)
    module_name = title |> String.replace(" ", "") |> String.trim()

    content =
      EEx.eval_file("priv/templates/main_module.eex",
        year: year,
        day: String.pad_leading(day, 2, "0"),
        title: module_name,
        module_documentation: module_docs_from_body(body)
      )

    File.mkdir_p(file_folder(day, year))
    write_day_file({day, year, body}, content)
    Mix.shell().info("Created Main Module")
    {day, year, body}
  end

  defp generate_day_file(false), do: false

  defp generate_test({day, year, body}) do
    title = title_from_body(body)
    file_name = title |> String.replace(" ", "_") |> String.downcase()
    module_name = title |> String.replace(" ", "") |> String.trim()

    content =
      EEx.eval_file("priv/templates/test_file.eex",
        year: year,
        day: String.pad_leading(day, 2, "0"),
        title: module_name
      )

    File.mkdir_p(test_file_folder(day, year))
    File.write!("#{test_file_folder(day, year)}/#{file_name}_test.exs", content)
    Mix.shell().info("Created Test File")
    {day, year, body}
  end

  defp generate_test(false), do: false

  defp generate_input({day, year, _body}) do
    case get_input(day, year) do
      %{status: 200, body: body} ->
        File.mkdir_p(input_file_folder(year))

        File.write!(
          "#{input_file_folder(year)}/day_#{String.pad_leading(day, 2, "0")}.txt",
          body |> String.trim()
        )

        Mix.shell().info("Created Input File")

      %{status: code, body: body} ->
        Mix.raise("Test Input HTTP Error #{code}: #{body}")
    end
  end

  defp generate_input(false), do: false

  defp folder_exists?(day, year) do
    day
    |> file_folder(year)
    |> Path.expand()
    |> File.exists?()
  end

  defp file_folder(day, year) do
    "lib/aoc/year_#{year}/day_#{String.pad_leading(day, 2, "0")}"
  end

  defp test_file_folder(day, year) do
    "test/aoc/year_#{year}/day_#{String.pad_leading(day, 2, "0")}"
  end

  defp input_file_folder(year) do
    "priv/inputs/year_#{year}"
  end

  @prepend_title_pattern ~r/--- Day \d+:/

  def title_from_body(body) do
    body
    |> Floki.parse_document!()
    |> Floki.find("article h2")
    |> List.first()
    |> Floki.text()
    |> String.replace(@prepend_title_pattern, "")
    |> String.replace(" ---", "")
    |> String.trim()
    |> String.replace("-", "_")
  end

  def module_docs_from_body(body) do
    body
    |> Floki.parse_document!()
    |> Floki.find("article.day-desc")
    |> document_to_markdown()
  end

  def part_2_docs_from_body(body) do
    [_part_1, part_2 | _] = body |> Floki.parse_document!() |> Floki.find("article.day-desc")
    document_to_markdown([part_2])
  end

  # Markdown for the articles, indented to sit inside a module's @moduledoc.
  defp document_to_markdown(articles) do
    articles
    |> Aoc.DayGenerator.Markdown.from_articles()
    |> String.split("\n")
    |> Enum.map_join("\n", fn
      "" -> ""
      line -> "  " <> line
    end)
  end

  @doc """
  Puts a `@moduledoc` holding `docs` at the top of the module in `body`.
  """
  def add_moduledoc(body, docs) do
    [defmodule_line, rest] = String.split(body, "\n", parts: 2)
    defmodule_line <> "\n  @moduledoc ~S\"\"\"\n" <> docs <> "\n  \"\"\"\n\n" <> rest
  end

  defp get_input(day, year) do
    {:ok, resp} = Aoc.Site.get_input(year, day)
    resp
  end

  @doc """
  Appends `docs` to the end of the first `@moduledoc` in `body`.
  """
  def find_and_append_moduledocs(body, docs) do
    [head, tail] = String.split(body, ~r/\n  """\n/, parts: 2)
    head <> "\n\n" <> String.trim_leading(docs, "\n") <> "\n  \"\"\"\n" <> tail
  end
end
