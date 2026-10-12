import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart';

void downloadBytes(List<int> bytes, String filename, String mimeType) {
  final data = Uint8List.fromList(bytes);
  final blob = Blob(
    [data.buffer.toJS].toJS,
    BlobPropertyBag(type: mimeType),
  );
  final url = URL.createObjectURL(blob);
  final anchor = (document.createElement('a') as HTMLAnchorElement)
    ..href = url
    ..download = filename
    ..style.display = 'none';
  document.body!.children.add(anchor);
  anchor.click();
  anchor.remove();
  URL.revokeObjectURL(url);
}
