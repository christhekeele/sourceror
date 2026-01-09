run_name = System.get_env("BENCH_RUN_NAME", "to_string")

read_code =
  fn name ->
    path =
      [__DIR__, "**", name]
      |> Path.join()
      |> Path.wildcard()
      |> List.first()

    source = File.read!(path)
    # Sourceror.parse_string!(source)
  end


Benchee.run(
  %{
    "String.split(list) |> Enum.map_join(dup)" => fn text ->
      {indent_str, indent} = {"  ", 1}
      text
      |> String.split(["\n", "\r", "\r\n"])
      |> Enum.map_join("\n", fn line ->
        String.duplicate(indent_str, indent) <> line
      end)
    end,
    "dup; String.split(list) |> Enum.map_join" => fn text ->
      {indent_str, indent} = {"  ", 1}
      indentation = String.duplicate(indent_str, indent)
      text
      |> String.split(["\n", "\r", "\r\n"])
      |> Enum.map_join("\n", fn line ->
        indentation <> line
      end)
    end,
    "String.split(regex) |> Enum.map_join(dup)" => fn text ->
      {indent_str, indent} = {"  ", 1}
      text
      |> String.split(~r/\r\n|\r|\n/)
      |> Enum.map_join("\n", fn line ->
        String.duplicate(indent_str, indent) <> line
      end)
    end,
    "dup; String.split(regex) |> Enum.map_join" => fn text ->
      {indent_str, indent} = {"  ", 1}
      indentation = String.duplicate(indent_str, indent)
      text
      |> String.split(~r/\r\n|\r|\n/)
      |> Enum.map_join("\n", fn line ->
        indentation <> line
      end)
    end,
    "String.replace(list, fn(<> dup))" => fn text ->
      {indent_str, indent} = {"  ", 1}
      String.duplicate(indent_str, indent) <> String.replace(text, ["\n", "\r", "\r\n"], & &1 <> String.duplicate(indent_str, indent))
    end,
    "dup; String.replace(list, fn(<>))" => fn text ->
      {indent_str, indent} = {"  ", 1}
      indentation = String.duplicate(indent_str, indent)
      indentation <> String.replace(text, ["\n", "\r", "\r\n"], & &1 <> indentation)
    end,
    "String.replace(regex, fn(<> dup))" => fn text ->
      {indent_str, indent} = {"  ", 1}
      String.duplicate(indent_str, indent) <> String.replace(text, ~r/\r\n|\r|\n/, & &1 <> String.duplicate(indent_str, indent))
    end,
    "dup; String.replace(regex, fn(<>))" => fn text ->
      {indent_str, indent} = {"  ", 1}
      indentation = String.duplicate(indent_str, indent)
      indentation <> String.replace(text, ~r/\r\n|\r|\n/, & &1 <> indentation)
    end,
    "String.replace(list, fn([] dup)) |> IO.iodata_to_binary" => fn text ->
      {indent_str, indent} = {"  ", 1}
      [String.duplicate(indent_str, indent), String.replace(text, ["\n", "\r", "\r\n"], & [&1 <> String.duplicate(indent_str, indent)])]
      |> IO.iodata_to_binary()
    end,
    "dup; String.replace(list, fn([])) |> IO.iodata_to_binary" => fn text ->
      {indent_str, indent} = {"  ", 1}
      indentation = String.duplicate(indent_str, indent)
      [indentation, String.replace(text, ["\n", "\r", "\r\n"], & [&1, indentation])]
      |> IO.iodata_to_binary()
    end,
    "String.replace(regex, fn([] dup)) |> IO.iodata_to_binary" => fn text ->
      {indent_str, indent} = {"  ", 1}
      [String.duplicate(indent_str, indent), String.replace(text, ~r/\r\n|\r|\n/, & [&1, String.duplicate(indent_str, indent)])]
      |> IO.iodata_to_binary()
    end,
    "dup; String.replace(regex, fn([])) |> IO.iodata_to_binary" => fn text ->
      {indent_str, indent} = {"  ", 1}
      indentation = String.duplicate(indent_str, indent)
      [indentation, String.replace(text, ~r/\r\n|\r|\n/, & [&1, indentation])]
      |> IO.iodata_to_binary()
    end,
  },
  inputs: %{
    "small" => read_code.("small.ex"),
    "medium" => read_code.("enum.ex"),
    "large" => read_code.("kernel.ex")
  },
  time: 10,
  memory_time: 4,
  formatters: [
    {Benchee.Formatters.HTML, file: Path.join([__DIR__, "outputs", run_name, "results.html"])},
    Benchee.Formatters.Console
  ]
)
