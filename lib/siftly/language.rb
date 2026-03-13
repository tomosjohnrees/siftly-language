# frozen_string_literal: true

require "siftly"

require_relative "language/version"
require_relative "language/helpers"
require_relative "language/non_english_text_filter"
require_relative "language/non_english_character_filter"

module Siftly
  module Language
    FILTERS = [
      NonEnglishTextFilter,
      NonEnglishCharacterFilter
    ].freeze

    def self.register!
      FILTERS.each do |filter|
        Siftly::Registry.register(filter, replace: true, metadata: { plugin: :language })
      end
    end
  end
end

Siftly::Language.register!
