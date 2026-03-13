# frozen_string_literal: true

module Siftly
  module Language
    class NonEnglishCharacterFilter < Siftly::Filter
      register_as :non_english_character

      DEFAULT_ALLOWED_PATTERN = %r{\A[a-zA-Z0-9\s\.,!?'"()\-@#$%&*+=;:/\\<>_\[\]{}|~`\n\r\u2019""—–…£×±]+\z}

      def call(value:, attribute: nil, record: nil, context: {})
        text = value.to_s
        allowed_pattern = config.fetch(:allowed_pattern, DEFAULT_ALLOWED_PATTERN)
        matched = !text.empty? && !text.match?(allowed_pattern)

        result(
          matched: matched,
          score: matched ? config.fetch(:weight, 0.5).to_f : 0.0,
          reason: matched ? "Message contains characters outside the allowed English-safe set" : nil,
          metadata: {
            allowed_pattern: allowed_pattern.source,
            attribute: attribute,
            context_keys: context.keys
          }
        )
      end
    end
  end
end
