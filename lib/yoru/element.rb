# frozen_string_literal: true

module Yoru
  # element
  module Element
    class << self
      def remove_empty(arr)
        arr.reject!(&:empty?)
        arr
      end

      def nil_to_empty(arr)
        arr.map { |v| v || '' }
      end
    end
  end
end
