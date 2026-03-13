# frozen_string_literal: true

require_relative "test_helper"

class SiftlyLanguageTest < Minitest::Test
  def test_non_english_character_filter_flags_disallowed_characters_in_short_text
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :non_english_character
    end

    result = Siftly.check(value: "Café pricing")

    assert result.spam?
    assert_equal [:non_english_character], result.matches.map(&:filter)
  end

  def test_non_english_character_filter_allows_common_unicode_punctuation
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :non_english_character
    end

    result = Siftly.check(value: "Hello — it’s me…")

    refute result.spam?
    assert_empty result.matches
  end

  def test_non_english_text_filter_allows_clear_english_text
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :non_english_text
    end

    result = Siftly.check(value: "Hello, I would like to know more about your web design services and pricing.")

    refute result.spam?
    assert_empty result.matches
  end

  def test_non_english_text_filter_flags_spanish_text
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :non_english_text
    end

    result = Siftly.check(value: "Hola, quiero saber mas sobre sus servicios y precios para mi sitio web.")

    assert result.spam?
    assert_equal [:non_english_text], result.matches.map(&:filter)
    assert_includes result.matches.first.metadata[:signals], :foreign_stopwords
    assert_equal :spanish, result.matches.first.metadata[:dominant_language]
  end

  def test_non_english_text_filter_flags_non_latin_scripts
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :non_english_text
    end

    result = Siftly.check(value: "Здравствуйте, хочу узнать стоимость ваших услуг и сроки запуска проекта.")

    assert result.spam?
    assert_includes result.matches.first.metadata[:signals], :non_latin_script
  end

  def test_non_english_text_filter_skips_short_ambiguous_text_by_default
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :non_english_text
    end

    result = Siftly.check(value: "Bonjour")

    refute result.spam?
    assert_equal true, result.filter_results.first.metadata[:insufficient_text]
  end

  def test_non_english_text_filter_can_be_tuned_for_short_messages
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :non_english_text

      config.filter :non_english_text do |filter|
        filter.min_words = 1
        filter.min_letters = 3
        filter.min_foreign_stopword_hits = 1
      end
    end

    result = Siftly.check(value: "Bonjour")

    assert result.spam?
    assert_equal :french, result.matches.first.metadata[:dominant_language]
  end
end
