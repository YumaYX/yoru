# frozen_string_literal: true

module Yoru
  # Pure operations shared by any sequence of strings.
  module Sequence
    module_function

    def remove_empty(table)
      table.reject(&:empty?)
    end

    def mark_as_discarded(table, reg)
      table.map { |element| element.match?(reg) ? '' : element }
    end

    def fill_blanks(table, new_arr)
      queue = new_arr.dup
      filled = table.map { |item| item.empty? ? queue.shift : item }
      ::Yoru::Element.nil_to_empty(filled + queue)
    end

    def process(table, reg, new_arr)
      fill_blanks(mark_as_discarded(table, reg), new_arr)
    end

    def mark_pacs_as_discarded(pacs, reg)
      pacs.map { |pac| pac.parent.match?(reg) ? nil : pac }
    end

    def fill_pac_blanks(pacs, new_pacs)
      queue = new_pacs.dup
      filled = pacs.map { |pac| pac.nil? ? queue.shift : pac }
      filled + queue
    end

    def process_pacs(pacs, reg, new_pacs)
      fill_pac_blanks(mark_pacs_as_discarded(pacs, reg), new_pacs)
    end
  end
end
