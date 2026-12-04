# frozen_string_literal: true

module Yoru
  # machine
  class Machine
    attr_reader :table

    def initialize(arr)
      @table = arr
    end

    def mark_as_discarded(reg)
      @table = ::Yoru::Sequence.mark_as_discarded(@table, reg)
      self
    end

    def fill_blanks(new_arr)
      @table = ::Yoru::Sequence.fill_blanks(@table, new_arr)
      self
    end
  end
end
