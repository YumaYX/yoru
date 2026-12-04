# frozen_string_literal: true

require 'test_helper'

class TestYoru < Minitest::Test
  def test_remove_empty_element
    input = ['a', '']
    expect = ['a']
    assert_equal(expect, ::Yoru::Element.remove_empty(input))
  end

  def test_nil_to_empty
    assert_equal(['', ''], ::Yoru::Element.nil_to_empty([nil, nil]))
  end
end
