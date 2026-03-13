# Siftly::Language

`siftly-language` flags text that looks non-English. Only use it if non-English submissions are actually unwanted in your workflow. If your product accepts international leads, enabling this blindly is incompetent.

## Installation

```ruby
gem "siftly"
gem "siftly-language"
```

```ruby
require "siftly"
require "siftly/language"
```

Requiring the gem registers its filters. It does not enable them.

## What This Gem Registers

- `:non_english_text`
- `:non_english_character`

Both filters inspect `value:` only.

## Quick Start

```ruby
Siftly.configure do |config|
  config.aggregator = :score
  config.threshold = 0.5
  config.use :non_english_text

  config.filter :non_english_text do |filter|
    filter.min_words = 5
    filter.weight = 0.8
  end
end

result = Siftly.check(
  value: "Hola, quiero saber mas sobre sus servicios y precios para mi sitio web.",
  attribute: :message
)

result.spam?                  # => true
result.matches.map(&:filter)  # => [:non_english_text]
```

## Filter Reference

### `:non_english_text`

Use this as the default language filter. It is much safer than strict character allowlisting.

It analyzes:

- non-Latin script usage
- stopword overlap across English, Dutch, French, German, Italian, Portuguese, and Spanish

It matches when either signal fires:

- non-Latin letter count is at least `min_non_latin_letters`
- or foreign-language stopword hits beat English hits and satisfy the configured ratio and count thresholds

Default behavior:

- `min_non_latin_letters` = `3`
- `min_words` = `5`
- `min_letters` = `20`
- `min_foreign_stopword_hits` = `2`
- `min_foreign_stopword_ratio` = `0.2`
- score = `signal_count * weight`
- `weight` = `0.5`

Important behavior:

- URLs and email addresses are stripped before tokenization
- text is treated as insufficient if token count is below `min_words` or letter count is below `min_letters`
- insufficient text returns a non-match and sets `metadata[:insufficient_text] = true`
- accented Latin text is normalized for stopword comparison, so `informacion` and `información` are treated similarly for that path

This is the filter to use for longer free-text fields such as `message`.

### `:non_english_character`

Use this only when you genuinely want character allowlisting, not language detection.

It matches when:

- input is non-empty
- and the text contains any character outside the allowed pattern

Default behavior:

- `allowed_pattern` permits ASCII letters, digits, whitespace, common punctuation, some symbols, and a small set of Unicode punctuation characters
- score = `weight`
- `weight` = `0.5`

Configuration keys:

- `allowed_pattern`
- `weight`

Important behavior:

- accented Latin characters such as `é` are outside the default pattern
- `Café pricing` will match even though it is obviously not spam
- this filter says nothing about language semantics; it is strict character screening

## Tuning Short Messages

If you want short greetings such as `Bonjour` to count, lower the insufficiency thresholds:

```ruby
Siftly.configure do |config|
  config.use :non_english_text

  config.filter :non_english_text do |filter|
    filter.min_words = 1
    filter.min_letters = 3
    filter.min_foreign_stopword_hits = 1
  end
end
```

## Practical Advice

- Use `:non_english_text` on message bodies.
- Avoid `:non_english_character` unless your acceptance policy is genuinely ASCII-like.
- If your company says it welcomes international customers, do not enable this gem and then act surprised by false positives.
