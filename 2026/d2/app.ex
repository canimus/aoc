defmodule Robot do
  @colors %{?r => 0, ?o => 1, ?y => 2, ?g => 3, ?b => 4, ?v => 5}
  @greedy_order [?r, ?v, ?b, ?g, ?y, ?o]

  @doc """
  Returns the total distance traveled by the robot.
  """
  def total_distance(program) when is_binary(program) do
    program
    |> String.to_charlist()
    |> Enum.reduce({0, 0}, fn ch, {current, total} ->
      target = Map.fetch!(@colors, ch)

      # Distance around the 6-color cycle, where 0 becomes 6.
      distance = Integer.mod(target - current - 1, 6) + 1

      {target, total + distance}
    end)
    |> elem(1)
  end

  @doc """
  Rearranges the program so that each move is as long as possible.
  """
  def rearrange(program) when is_binary(program) do
    counts = program |> String.to_charlist() |> Enum.frequencies()

    Enum.map_join(@greedy_order, "", fn ch ->
      String.duplicate(<<ch>>, Map.get(counts, ch, 0))
    end)
  end
end
