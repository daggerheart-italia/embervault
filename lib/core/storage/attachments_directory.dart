import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Where managed images live. Shared by the attachment service and backups.
Future<Directory> defaultAttachmentsDirectory() async => Directory(
  p.join((await getApplicationSupportDirectory()).path, 'attachments'),
);
