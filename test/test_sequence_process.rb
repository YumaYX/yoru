# frozen_string_literal: true

require 'test_helper'

class TestYoruSequenceProcess < Minitest::Test
  PATTERNS = [
    {
      table: %w[A1 A2 A3 B1 B2 B3 A4 A5 B4 B5 A6 B6],
      reg: /^A/,
      new_arr: %w[C1 C2 C3 C4 C5 C6],
      expected: %w[C1 C2 C3 B1 B2 B3 C4 C5 B4 B5 C6 B6]
    },
    {
      table: %w[B1 A1 B2 A2],
      reg: /^A/,
      new_arr: %w[C1 C2 C3],
      expected: %w[B1 C1 B2 C2 C3]
    },
    {
      table: %w[A1 B1],
      reg: /^A/,
      new_arr: %w[C1 C2],
      expected: %w[C1 B1 C2]
    },
    {
      table: %w[A1 A2 B1],
      reg: /^A/,
      new_arr: %w[C1],
      expected: ['C1', '', 'B1']
    },
    {
      table: %w[A1 B1],
      reg: /^Z/,
      new_arr: %w[C1],
      expected: %w[A1 B1 C1]
    },
    {
      table: %w[A1 A2],
      reg: /^A/,
      new_arr: %w[C1 C2 C3],
      expected: %w[C1 C2 C3]
    },
    {
      table: ['A1', '', 'B1'],
      reg: /^A/,
      new_arr: %w[C1],
      expected: ['C1', '', 'B1']
    },
    {
      table: [],
      reg: /^A/,
      new_arr: %w[C1 C2],
      expected: %w[C1 C2]
    },
    {
      table: %w[A1 B1],
      reg: /^A/,
      new_arr: [],
      expected: ['', 'B1']
    },
    {
      table: ['A1'],
      reg: /^A/,
      new_arr: [nil, 'C1'],
      expected: ['', 'C1']
    }
  ].freeze

  def test_process_fixed_patterns_repeated_five_times
    PATTERNS.each_with_index do |pattern, index|
      table = pattern[:table].dup
      new_arr = pattern[:new_arr].dup

      5.times do |round|
        assert_process(pattern, table, new_arr, "pattern=#{index + 1} round=#{round + 1}")
      end
    end
  end

  private

  def assert_process(pattern, table, new_arr, message)
    result = ::Yoru::Sequence.process(table, pattern[:reg], new_arr)

    assert_equal(pattern[:expected], result, message)
    assert_equal(pattern[:table], table, "table was changed: #{message}")
    assert_equal(pattern[:new_arr], new_arr, "new_arr was changed: #{message}")
    refute_same(table, result, "result is the same object as table: #{message}")
  end
end
