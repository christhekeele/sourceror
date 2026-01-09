run_name = System.get_env("BENCH_RUN_NAME", "to_string")

read_code =
  fn name ->
    path =
      [__DIR__, "**", name]
      |> Path.join()
      |> Path.wildcard()
      |> List.first()

    source = File.read!(path)
    Sourceror.parse_string!(source)
  end


Benchee.run(
  %{
    "Macro.to_string/1" => fn ast ->
      Macro.to_string(ast)
    end,
    "Sourceror.to_string/1" => fn ast ->
      Sourceror.to_string(ast)
    end,
    "Sourceror.to_string/1 with indent 0" => fn ast ->
      Sourceror.to_string(ast, indent: 0)
    end,
    "Sourceror.to_string/2 with indent 2" => fn ast ->
      Sourceror.to_string(ast, indent: 2)
    end
  },
  inputs: %{
    "small" => read_code.("small.ex"),
    "medium" => read_code.("enum.ex"),
    "large" => read_code.("kernel.ex")
  },
  time: 5,
  memory_time: 2,
  formatters: [
    {Benchee.Formatters.HTML, file: Path.join([__DIR__, "outputs", run_name, "results.html"])},
    Benchee.Formatters.Console
  ]
)
