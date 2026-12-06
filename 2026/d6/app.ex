defmodule Airfield do
  @moduledoc """
  Day 6: Obscured Airfield.

  The wiring describes a full square grid graph.

  * Part one: the light in the exact middle is the graph's center (the node
    with minimal eccentricity).
  * Part two: reconstruct integer grid coordinates up to the 8 symmetries of a
    square, then use lights 1, 2 and 3 to pick the correct orientation.
  """

  # Actual placement of lights 1, 2 and 3 for the real input.
  @anchors %{1 => {47, 30}, 2 => {29, 59}, 3 => {56, 35}}

  ## Part one ###############################################################

  def solve(path \\ "input.txt") do
    graph = path |> File.read!() |> parse()

    graph
    |> Map.keys()
    |> Enum.map(fn node -> {node, eccentricity(graph, node)} end)
    |> Enum.min_by(fn {_node, ecc} -> ecc end)
    |> elem(0)
  end

  ## Part two ###############################################################

  def part_two(path \\ "input.txt") do
    graph = path |> File.read!() |> parse()
    coords = grid_coordinates(graph)

    {r1, c1} = Map.fetch!(coords, 1)
    origin = {r1, c1}

    q2 = sub(Map.fetch!(coords, 2), origin)
    q3 = sub(Map.fetch!(coords, 3), origin)
    v2 = sub(@anchors[2], @anchors[1])
    v3 = sub(@anchors[3], @anchors[1])

    transform =
      Enum.find(symmetries(), fn t -> t.(q2) == v2 and t.(q3) == v3 end)
      |> case do
        nil -> raise "no orientation matches the three anchors"
        t -> t
      end

    add(@anchors[1], transform.(sub(Map.fetch!(coords, 2026), origin)))
  end

  # Reconstruct canonical integer coordinates for every light, up to a
  # rotation/reflection of the square.
  defp grid_coordinates(graph) do
    n = graph |> map_size() |> :math.sqrt() |> round()
    corners = for {node, nbrs} <- graph, MapSet.size(nbrs) == 2, do: node
    a = hd(corners)

    dist_a = distances(graph, a)

    # A corner adjacent to `a` lies n-1 steps away along one side of the square.
    e = Enum.find(corners, fn c -> c != a and dist_a[c] == n - 1 end)
    dist_e = distances(graph, e)

    for node <- Map.keys(graph), into: %{} do
      da = Map.fetch!(dist_a, node)
      de = Map.fetch!(dist_e, node)
      r = div(da + de - (n - 1), 2)
      c = da - r
      {node, {r, c}}
    end
  end

  # All dihedral symmetries of the integer grid.
  defp symmetries do
    [
      fn {r, c} -> {r, c} end,
      fn {r, c} -> {r, -c} end,
      fn {r, c} -> {-r, c} end,
      fn {r, c} -> {-r, -c} end,
      fn {r, c} -> {c, r} end,
      fn {r, c} -> {c, -r} end,
      fn {r, c} -> {-c, r} end,
      fn {r, c} -> {-c, -r} end
    ]
  end

  defp sub({r1, c1}, {r2, c2}), do: {r1 - r2, c1 - c2}
  defp add({r1, c1}, {r2, c2}), do: {r1 + r2, c1 + c2}

  ## Parsing / graph helpers #################################################

  defp parse(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.reduce(%{}, fn line, acc ->
      [from, rest] = String.split(line, "-", parts: 2)
      from = String.to_integer(String.trim(from))

      tos =
        rest
        |> String.split(",", trim: true)
        |> Enum.map(&(&1 |> String.trim() |> String.to_integer()))

      Enum.reduce(tos, Map.put_new(acc, from, MapSet.new()), fn to, acc ->
        acc
        |> Map.update!(from, &MapSet.put(&1, to))
        |> Map.put_new(to, MapSet.new())
        |> Map.update!(to, &MapSet.put(&1, from))
      end)
    end)
  end

  defp eccentricity(graph, start) do
    graph |> distances(start) |> Map.values() |> Enum.max()
  end

  defp distances(graph, start) do
    bfs(graph, :queue.from_list([{start, 0}]), %{start => 0})
  end

  defp bfs(graph, queue, dist) do
    case :queue.out(queue) do
      {:empty, _} ->
        dist

      {{:value, {node, d}}, queue} ->
        {queue, dist} =
          graph
          |> Map.fetch!(node)
          |> Enum.reduce({queue, dist}, fn neighbor, {q, dist} ->
            if Map.has_key?(dist, neighbor) do
              {q, dist}
            else
              {:queue.in({neighbor, d + 1}, q), Map.put(dist, neighbor, d + 1)}
            end
          end)

        bfs(graph, queue, dist)
    end
  end
end

IO.puts("Part 1: #{Airfield.solve()}")

{row, col} = Airfield.part_two()
IO.puts("Part 2: #{row},#{col}")
