defmodule Barcode do
  @moduledoc """
  Day 4: Perilous Pier

  A sequence of `p` instructions reproduces a barcode when no residue class
  modulo `p` contains two different known colors. The answer for a barcode is
  the smallest such `p`.
  """

  import Bitwise

  @input "2026/d4/input.txt"
  @colors [?r, ?o, ?y, ?g, ?b, ?v]

  @doc "Part 1: treat every line as its own barcode."
  def part_1(path \\ @input) do
    path
    |> File.stream!()
    |> Stream.map(&String.trim/1)
    |> Stream.reject(&(&1 == ""))
    |> Enum.reduce(0, fn line, total -> total + min_instructions(line) end)
  end

  @doc "Part 2: the whole document is one barcode; remove all whitespace."
  def part_2(path \\ @input) do
    path
    |> File.read!()
    |> String.replace(~r/\s+/, "")
    |> min_instructions()
  end

  @doc "Fewest instructions needed to print one barcode (`?` is a wildcard)."
  def min_instructions(barcode) do
    chars = String.to_charlist(barcode)
    n = length(chars)
    masks = build_masks(chars)

    # p = n always works, so Enum.find/2 is guaranteed to succeed.
    Enum.find(1..n, fn p -> valid_period?(masks, p, n) end)
  end

  defp build_masks(chars) do
    color_index = @colors |> Enum.with_index() |> Map.new()

    chars
    |> Enum.with_index()
    |> Enum.reduce(List.duplicate(0, length(@colors)), fn
      {??, _position}, masks ->
        masks

      {color, position}, masks ->
        index = Map.fetch!(color_index, color)
        List.update_at(masks, index, &(&1 ||| 1 <<< position))
    end)
  end

  # True when every residue class modulo `p` contains at most one known color.
  defp valid_period?(masks, p, n) do
    low_bits = (1 <<< p) - 1

    masks
    |> Enum.reduce_while(0, fn mask, seen ->
      folded = fold(mask, p, n) &&& low_bits

      if (folded &&& seen) != 0 do
        {:halt, :conflict}
      else
        {:cont, seen ||| folded}
      end
    end)
    |> case do
      :conflict -> false
      _seen -> true
    end
  end

  # OR together the mask shifted by 0, p, 2p, ... (all multiples of p below n)
  # using doubling: after each step the covered multipliers double.
  defp fold(folded, shift, n) when shift < n do
    fold(folded ||| folded >>> shift, shift * 2, n)
  end

  defp fold(folded, _shift, _n), do: folded
end

IO.puts("Part 1: #{Barcode.part_1()}")
IO.puts("Part 2: #{Barcode.part_2()}")
