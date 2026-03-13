# frozen_string_literal: true

module Siftly
  module Language
    module Helpers
      ENGLISH_STOPWORDS = %w[
        a about an and are as at be but by for from had has have he her hers him his
        how i if in into is it its me my of on or our ours she so that the their
        theirs them they this to was we were what when where which who why will with
        you your yours
      ].freeze

      FOREIGN_STOPWORDS = {
        dutch: %w[aan als bij dat de den der die dit een en er het hij hoe ik in is je met niet of om ons op te tot u van voor wat we ze zich],
        french: %w[alors au aux avec bonjour ce ces dans de des du elle en est et il je la le les lui mais me meme mes moi mon ne nos nous ou par pas pour que qui se ses sur te tu un une vos vous],
        german: %w[aber als am an auch auf aus bei bin bis das dem den der des die doch du durch ein eine einer einem einen er es für im in ist ja mit nach nicht nur oder sein sich sie sind so um und uns vom von vor wie wir zu zum zur],
        italian: %w[a ad al alla anche che chi con da del della di e ed gli i il in la le ma mi ne nel no non o per piu se si sono su tra un una voi],
        portuguese: %w[a ao aos as com da das de do dos e em entre esta este eu na nas no nos o os para por que se sem seu sua suas um uma voce voces],
        spanish: %w[a al algo como con de del el ella en entre es esta este hola la las lo los mas me mi muy para pero por que se sin su sus te tu un una uno y yo]
      }.freeze

      module_function

      def normalize_text(value)
        value.to_s.downcase.gsub(%r{https?://\S+}, " ").gsub(/\S+@\S+/, " ").strip
      end

      def tokenize(text)
        text.scan(/\p{L}+/).map { |token| strip_diacritics(token) }
      end

      def letter_count(text)
        text.scan(/\p{L}/).length
      end

      def non_latin_letter_count(text)
        text.scan(/\p{L}/).count { |letter| !letter.match?(/\p{Latin}/) }
      end

      def stopword_hits(tokens, stopwords)
        lexicon = stopwords.to_h { |word| [word, true] }
        tokens.count { |token| lexicon[token] }
      end

      def foreign_language_hits(tokens)
        FOREIGN_STOPWORDS.transform_values { |stopwords| stopword_hits(tokens, stopwords) }
      end

      def strip_diacritics(token)
        token.unicode_normalize(:nfkd).gsub(/\p{Mn}/, "")
      end
    end
  end
end
