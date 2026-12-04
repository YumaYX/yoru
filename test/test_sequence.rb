# frozen_string_literal: true

require 'test_helper'

class TestYoruSequence < Minitest::Test
  def test_remove_empty
    table = ['a', '', 'b', '']

    result = ::Yoru::Sequence.remove_empty(table)

    assert_equal(%w[a b], result)
    assert_equal(['a', '', 'b', ''], table)
    refute_same(table, result)
  end

  def test_mark_as_discarded
    table = %w[1 1 1 2 2 2 1 1 2 2 1 2]

    result = ::Yoru::Sequence.mark_as_discarded(table, /1/)

    assert_equal(['', '', '', '2', '2', '2', '', '', '2', '2', '', '2'], result)
    assert_equal(%w[1 1 1 2 2 2 1 1 2 2 1 2], table)
  end

  def test_fill_blanks
    table = ['', '', '', '2', '2', '2', '', '', '2', '2', '', '2']
    add_arr = %w[3 3 3 3 3 3]

    result = ::Yoru::Sequence.fill_blanks(table, add_arr)

    assert_equal(%w[3 3 3 2 2 2 3 3 2 2 3 2], result)
    assert_equal(['', '', '', '2', '2', '2', '', '', '2', '2', '', '2'], table)
    assert_equal(%w[3 3 3 3 3 3], add_arr)
  end

  def test_fill_blanks_when_add_arr_is_longer
    result = ::Yoru::Sequence.fill_blanks(['', 'B'], %w[C C])

    assert_equal(%w[C B C], result)
  end

  def test_fill_blanks_when_add_arr_is_shorter
    result = ::Yoru::Sequence.fill_blanks(['', '', 'B'], ['C'])

    assert_equal(['C', '', 'B'], result)
  end
end
