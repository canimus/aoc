Mix.install([{:nx, "~> 0.9"}], verbose: false)

defmodule Sq do
  def count_for_d(m, d) do
    n = Nx.axis_size(m, 0)
    cols = Nx.axis_size(m, 1)
    tl = Nx.slice(m, [0, 0], [n - d, cols - d])
    tr = Nx.slice(m, [0, d], [n - d, cols - d])
    bl = Nx.slice(m, [d, 0], [n - d, cols - d])
    br = Nx.slice(m, [d, d], [n - d, cols - d])
    tl |> Nx.multiply(tr) |> Nx.multiply(bl) |> Nx.multiply(br) |> Nx.sum() |> Nx.to_number()
  end

  def total(m) do
    n = Nx.axis_size(m, 0)
    cols = Nx.axis_size(m, 1)
    Enum.reduce(1..(min(n, cols) - 1), 0, fn d, acc -> acc + count_for_d(m, d) end)
  end
end

defmodule MapParser do
  # Dedicated, fast conversion for the two known characters
  defp char_to_int(?#), do: 1
  defp char_to_int(?.), do: 0

  def parse_line(line) do
    # Use a binary comprehension to build the list directly
    for <<char <- line>> do
      char_to_int(char)
    end
  end

  def parse_map(lines) do
    Enum.map(lines, &parse_line/1)
  end
end

defmodule RotSquares do
  @doc """
  Count all squares (any rotation) whose four corners are trees.
  Takes the parsed 0/1 grid (list of rows) from MapParser.
  """
  def count(grid) do
    trees = grid_to_set(grid)

    pts = MapSet.to_list(trees) |> Enum.with_index()

    total =
      for {p, i} <- pts, {q, j} <- pts, i != j, reduce: 0 do
        acc ->
          {r1, c1} = p
          {r2, c2} = q
          dr = r2 - r1
          dc = c2 - c1
          # Rotate (dr, dc) by +90° → (-dc, dr), anchored at Q and P
          r3 = r2 - dc
          c3 = c2 + dr
          r4 = r1 - dc
          c4 = c1 + dr

          if MapSet.member?(trees, {r3, c3}) and MapSet.member?(trees, {r4, c4}) do
            acc + 1
          else
            acc
          end
      end

    # Each square counted 4 times (once per directed edge)
    div(total, 4)
  end

  # Convert parsed 0/1 grid (list of rows) into a MapSet of {r, c} tree coords
  defp grid_to_set(grid) do
    grid
    |> Enum.with_index()
    |> Enum.reduce(MapSet.new(), fn {row, r}, acc ->
      row
      |> Enum.with_index()
      |> Enum.reduce(acc, fn {val, c}, acc2 ->
        if val == 1, do: MapSet.put(acc2, {r, c}), else: acc2
      end)
    end)
  end
end
