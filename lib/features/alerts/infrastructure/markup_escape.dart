/// Escapes [text] for the markup subset of the notification specification
/// (`&`, `<`, `>`, and quotes), so a hardware name cannot inject tags.
String escapeMarkup(String text) => text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&apos;');
