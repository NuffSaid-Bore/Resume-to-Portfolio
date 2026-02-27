class DroppedFile{
  final String name;
  final List<int> bytes;
  final String mime;
  final String url;

  DroppedFile({
    required this.name,
    required this.bytes,
    required this.mime,
    required this.url,
  });


  String get size {

    final kb = bytes.length / 1024;
    final mb = kb / 1024;

    return mb > 1 
    ? '${mb.toStringAsFixed(2)} MB'
    : '${kb.toStringAsFixed(2)} KB';
  }
}