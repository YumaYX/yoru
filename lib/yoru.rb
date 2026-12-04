# frozen_string_literal: true

require_relative 'yoru/version'

module Yoru
  class Error < StandardError; end
  # Your code goes here...
end

require_relative 'yoru/element'
require_relative 'yoru/sequence'
require_relative 'yoru/machine'
require_relative 'yoru/parent_and_child'
require_relative 'yoru/core_ext/string'
