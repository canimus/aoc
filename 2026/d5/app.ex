defmodule Microwave do
  @moduledoc """
  Day 5: Rhythmic Factory

  Starting from a displayed value of `0`, a fancy microwave can apply its
  buttons to reach other values. Each distinct reachable number is counted once.

  Part 1 allows at most three presses. Part 2 allows any number of presses, but
  the screen holds at most four digits: a press whose result would exceed 9999
  does nothing, which bounds the reachable state space.
  """

  @input "2026/d5/input.txt"
  @limit 9999

  @doc "Part 1: sum of every number reachable in at most three button presses."
  def solve(path \\ @input) do
    path
    |> read_buttons()
    |> reachable(3)
    |> Enum.sum()
  end

  @doc "Part 2: sum of every number reachable with any number of presses."
  def solve_all(path \\ @input) do
    path
    |> read_buttons()
    |> reachable_all()
    |> Enum.sum()
  end

  defp read_buttons(path), do: path |> File.read!() |> parse_buttons()

  @doc "Set of all values reachable in at most `max_presses` presses."
  def reachable(buttons, max_presses) do
    Enum.reduce(1..max_presses, MapSet.new([0]), fn _press, seen ->
      frontier =
        seen
        |> Enum.flat_map(fn value ->
          Enum.map(buttons, &press(&1, value))
        end)
        |> MapSet.new()

      MapSet.union(seen, frontier)
    end)
  end

  @doc """
  Set of all values reachable with any number of presses, given the screen can
  display at most four digits. A press that would exceed that is a no-op.
  """
  def reachable_all(buttons, limit \\ @limit) do
    search([0], MapSet.new([0]), buttons, limit)
  end

  defp search([], seen, _buttons, _limit), do: seen

  defp search([value | queue], seen, buttons, limit) do
    {seen, queue} =
      Enum.reduce(buttons, {seen, queue}, fn button, {seen, queue} ->
        next = press(button, value)

        if next <= limit and not MapSet.member?(seen, next) do
          {MapSet.put(seen, next), [next | queue]}
        else
          {seen, queue}
        end
      end)

    search(queue, seen, buttons, limit)
  end

  @doc "Parses space-separated button labels like `[/3]`, `[oct]`, `[1->9]`."
  def parse_buttons(text) do
    ~r/\[([^\]]+)\]/
    |> Regex.scan(text, capture: :all_but_first)
    |> Enum.map(fn [label] -> parse_button(label) end)
  end

  defp parse_button("oct"), do: :oct
  defp parse_button("bksp"), do: :bksp
  defp parse_button("*" <> n), do: {:mul, String.to_integer(n)}
  defp parse_button("/" <> n), do: {:div, String.to_integer(n)}

  defp parse_button(label) do
    case String.split(label, "->") do
      [a, b] -> {:replace, String.to_integer(a), String.to_integer(b)}
      _ -> {:append, label |> String.to_integer() |> rem(10)}
    end
  end

  @doc "Applies one button to the currently displayed value."
  def press(:oct, value), do: value |> Integer.to_string(8) |> String.to_integer()
  def press(:bksp, 0), do: 0
  def press(:bksp, value), do: div(value, 10)
  def press({:append, digit}, 0), do: digit
  def press({:append, digit}, value), do: value * 10 + digit
  def press({:mul, factor}, value), do: value * factor
  def press({:div, divisor}, value), do: div(value, divisor)

  def press({:replace, from, to}, value) do
    value
    |> Integer.to_string()
    |> String.replace(Integer.to_string(from), Integer.to_string(to))
    |> String.to_integer()
  end
end

IO.puts("Part 1: #{Microwave.solve()}")
IO.puts("Part 2: #{Microwave.solve_all()}")
