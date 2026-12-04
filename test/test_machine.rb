# frozen_string_literal: true

require 'test_helper'

class TestYoruMachine < Minitest::Test
  def setup
    arr = %w[1 1 1 2 2 2 1 1 2 2 1 2]
    @obj = ::Yoru::Machine.new(arr)
  end

  def test_mark_as_discarded
    @obj.mark_as_discarded(/1/)
    expect = ['', '', '', '2', '2', '2', '', '', '2', '2', '', '2']
    assert_equal(expect, @obj.table)

    add_arr = %w[3 3 3 3 3 3]
    @obj.fill_blanks(add_arr)
    expect = %w[3 3 3 2 2 2 3 3 2 2 3 2]
    assert_equal(expect, @obj.table)
  end

  def test_fill_blanks_long
    obj = ::Yoru::Machine.new(%w[A B])
    obj.mark_as_discarded(/A/)

    add_arr = %w[C C]
    obj.fill_blanks(add_arr)

    assert_equal(%w[C B C], obj.table)
  end

  def test_fill_blanks_long_r
    obj = ::Yoru::Machine.new(%w[A B])
    obj.mark_as_discarded(/B/)

    add_arr = %w[C C]
    obj.fill_blanks(add_arr)

    assert_equal(%w[A C C], obj.table)
  end

  def test_fill_blanks_short
    obj = ::Yoru::Machine.new(%w[A A B])
    obj.mark_as_discarded(/A/)

    add_arr = ['C']
    obj.fill_blanks(add_arr)

    assert_equal(['C', '', 'B'], obj.table)
  end
end
