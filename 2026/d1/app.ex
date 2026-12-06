defmodule Aoc do
  @input "2026/d1/input.txt"

  def part_1 do
    @input
    |> read_numbers()
    |> Enum.frequencies()
    |> top_by_count(3, :desc)
    |> Enum.product()
  end

  def part_2 do
    @input
    |> read_numbers()
    |> Enum.frequencies()
    |> top_by_count(3, :asc)
    |> Enum.product()
  end

  defp read_numbers(path) do
    path
    |> File.read!()
    |> String.split()
    |> Enum.map(&String.to_integer/1)
  end

  defp top_by_count(frequencies, n, order) do
    frequencies
    |> Enum.sort_by(&elem(&1, 1), order)
    |> Enum.take(n)
    |> Enum.map(&elem(&1, 0))
  end
end
