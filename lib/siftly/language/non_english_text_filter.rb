# frozen_string_literal: true

module Siftly
  module Language
    class NonEnglishTextFilter < Siftly::Filter
      register_as :non_english_text

      def call(value:, attribute: nil, record: nil, context: {})
        text = Helpers.normalize_text(value)
        tokens = Helpers.tokenize(text)
        metadata = {
          attribute: attribute,
          context_keys: context.keys,
          token_count: tokens.length,
          letter_count: Helpers.letter_count(text)
        }

        return result(matched: false, metadata: metadata.merge(insufficient_text: true)) if insufficient_text?(tokens, metadata[:letter_count])

        signals = []
        non_latin_letters = Helpers.non_latin_letter_count(text)

        if non_latin_letters >= config.fetch(:min_non_latin_letters, 3).to_i
          signals << :non_latin_script
        end

        english_hits = Helpers.stopword_hits(tokens, Helpers::ENGLISH_STOPWORDS)
        foreign_hits = Helpers.foreign_language_hits(tokens)
        dominant_language, dominant_language_hits = foreign_hits.max_by { |_, hits| hits }
        dominant_language = nil if dominant_language_hits.to_i.zero?

        if likely_foreign_language?(tokens.length, english_hits, dominant_language_hits.to_i)
          signals << :foreign_stopwords
        end

        matched = signals.any?

        result(
          matched: matched,
          score: matched ? signals.length * config.fetch(:weight, 0.5).to_f : 0.0,
          reason: matched ? build_reason(signals, dominant_language) : nil,
          metadata: metadata.merge(
            signals: signals,
            non_latin_letters: non_latin_letters,
            english_stopword_hits: english_hits,
            dominant_language: dominant_language,
            dominant_language_hits: dominant_language_hits.to_i
          )
        )
      end

      private

      def insufficient_text?(tokens, letter_count)
        tokens.length < config.fetch(:min_words, 5).to_i ||
          letter_count < config.fetch(:min_letters, 20).to_i
      end

      def likely_foreign_language?(token_count, english_hits, dominant_language_hits)
        dominant_language_hits >= config.fetch(:min_foreign_stopword_hits, 2).to_i &&
          dominant_language_hits > english_hits &&
          (dominant_language_hits.to_f / token_count) >= config.fetch(:min_foreign_stopword_ratio, 0.2).to_f
      end

      def build_reason(signals, dominant_language)
        return "Message contains non-Latin script characters" if signals == [:non_latin_script]
        return "Message matches common #{dominant_language} stopwords more than English" if signals == [:foreign_stopwords]

        "Message looks non-English from script and stopword signals"
      end
    end
  end
end
