import 'dart:io';

/// [path] is relative to the root and `/` separated on every platform.
typedef TreeEntry = ({
  FileSystemEntity entity,
  String path,
  List<String> segments,
});

const irExtension = '.ir';

final RegExp _separator = RegExp(r'[\\/]');

/// Skips `.git`. Sorted by path, so a directory precedes its content.
List<TreeEntry> walk(Directory root) {
  final found = <TreeEntry>[];
  void visit(Directory dir, List<String> parents) {
    for (final entity in dir.listSync(followLinks: false)) {
      final segments = [...parents, entity.path.split(_separator).last];
      if (parents.isEmpty && segments.first == '.git') continue;
      found.add((entity: entity, path: segments.join('/'), segments: segments));
      if (entity is Directory) visit(entity, segments);
    }
  }

  visit(root, const []);
  return found..sort((a, b) => a.path.compareTo(b.path));
}

bool hasIrExtension(String fileName) =>
    fileName.toLowerCase().endsWith(irExtension);

bool isCategorisedIrFile(List<String> segments) =>
    segments.length > 1 &&
    hasIrExtension(segments.last) &&
    !segments.any((segment) => segment.startsWith('.'));
