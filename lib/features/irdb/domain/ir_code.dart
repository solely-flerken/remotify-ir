/// `[protocol, address, command]` if parsed, `[frequency, p1, p2, ...]` if raw.
typedef IrCode = List<Object>;

extension IrCodeLayout on IrCode {
  bool get isParsed => first is String;
}

/// `[name, code]` pairs in file order, which matters because the first name
/// matching a label wins at lookup.
typedef CodeSet = List<List<Object>>;
