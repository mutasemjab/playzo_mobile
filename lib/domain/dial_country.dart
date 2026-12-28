class DialCountry {
  const DialCountry(this.iso, this.prefix, this.arabic, this.english);
  final String iso, prefix, arabic, english;
  String name(bool ar) => ar ? arabic : english;
  bool matches(String query) {
    String fold(String value) =>
        latinDigits(value)
            .toLowerCase()
            .replaceAll(RegExp('[أإآ]'), 'ا')
            .replaceAll('ة', 'ه')
            .replaceAll(' ', '');
    return fold('$iso $prefix $arabic $english').contains(fold(query));
  }
}

String latinDigits(String value) => String.fromCharCodes(
  value.runes.map((c) {
    if (c >= 0x660 && c <= 0x669) return c - 0x660 + 48;
    if (c >= 0x6f0 && c <= 0x6f9) return c - 0x6f0 + 48;
    return c;
  }),
);
