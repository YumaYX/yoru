# frozen_string_literal: true

require 'test_helper'

class TestYoruSequenceProcessPacs < Minitest::Test
  PATTERNS = [
    {
      pacs: [%w[A1 A1-1 A1-2], %w[A2 A2-1]],
      reg: /A1/,
      new_pacs: [%w[A4 A4-1]],
      expected: [%w[A4 A4-1], %w[A2 A2-1]]
    },
    {
      pacs: [%w[A1], %w[A2], %w[A3]],
      reg: /A/,
      new_pacs: [%w[B1 B1-1], %w[B2 B2-1], %w[B3 B3-1], %w[B4 B4-1]],
      expected: [%w[B1 B1-1], %w[B2 B2-1], %w[B3 B3-1], %w[B4 B4-1]]
    },
    {
      pacs: [%w[A1], %w[A2]],
      reg: /A/,
      new_pacs: [%w[B1 B1-1], %w[B2 B2-1]],
      expected: [%w[B1 B1-1], %w[B2 B2-1]]
    },
    {
      pacs: [%w[A1], %w[A2], %w[A3]],
      reg: /A/,
      new_pacs: [%w[B1 B1-1]],
      expected: [%w[B1 B1-1], nil, nil]
    },
    {
      pacs: [%w[A1], %w[A2]],
      reg: /Z/,
      new_pacs: [%w[B1 B1-1]],
      expected: [%w[A1], %w[A2], %w[B1 B1-1]]
    },
    {
      pacs: [],
      reg: /A/,
      new_pacs: [%w[B1 B1-1], %w[B2 B2-1]],
      expected: [%w[B1 B1-1], %w[B2 B2-1]]
    },
    {
      pacs: [%w[A1], %w[A2]],
      reg: /A1/,
      new_pacs: [],
      expected: [nil, %w[A2]]
    },
    {
      pacs: [%w[A1], %w[A2]],
      reg: /Z/,
      new_pacs: [],
      expected: [%w[A1], %w[A2]]
    },
    {
      pacs: [%w[A1 A1-1 A1-2], %w[A2 A2-1 A2-2]],
      reg: /^A1$/,
      new_pacs: [%w[B1 B1-1]],
      expected: [%w[B1 B1-1], %w[A2 A2-1 A2-2]]
    },
    {
      pacs: [%w[A1], %w[A2], %w[A3]],
      reg: /A1|A3/,
      new_pacs: [%w[B1 B1-1]],
      expected: [%w[B1 B1-1], %w[A2], nil]
    }
  ].freeze

  def test_process_pacs_fixed_patterns_repeated_five_times
    PATTERNS.each_with_index do |pattern, index|
      pacs = build_pacs(pattern[:pacs])
      new_pacs = build_pacs(pattern[:new_pacs])
      expected = build_pacs(pattern[:expected])

      5.times do |round|
        assert_process_pacs(pattern, pacs, new_pacs, expected, "pattern=#{index + 1} round=#{round + 1}")
      end
    end
  end

  private

  def build_pacs(families)
    families.map do |family|
      next if family.nil?

      pac = ::Yoru::ParentAndChild.new(family.first)
      pac.add_child(family.drop(1))
      pac
    end
  end

  def assert_process_pacs(pattern, pacs, new_pacs, expected, message)
    result = ::Yoru::Sequence.process_pacs(pacs, pattern[:reg], new_pacs)

    assert_equal(parent_keys(expected), parent_keys(result), message)
    assert_equal(pattern[:pacs].map(&:first), parent_keys(pacs), "pacs was changed: #{message}")
    assert_equal(pattern[:new_pacs].map(&:first), parent_keys(new_pacs), "new_pacs was changed: #{message}")
    refute_same(pacs, result, "result is the same object as pacs: #{message}")
  end

  def parent_keys(pacs)
    pacs.map { |pac| pac&.parent }
  end
end
