import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pet_growth_app/features/album/album_data.dart';

void main() {
  late Directory tempRoot;

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('upload_file_store_test');
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  test('暂存复制文件并计入占用，clearAll 清空目录', () async {
    final source = File('${tempRoot.path}/source.png');
    await source.writeAsBytes(List<int>.filled(1024, 7));
    final store = DeviceUploadFileStore(
      documentsDirectory: () async => tempRoot,
    );

    final staged = await store.stage(
      PickedImage(path: source.path, fileName: 'source.png', sizeBytes: 1024),
    );
    expect(staged, contains('uploads'));
    expect(await File(staged).exists(), isTrue);
    expect(await store.sizeInBytes(), 1024);

    await store.discard(staged);
    expect(await File(staged).exists(), isFalse);
    expect(await store.sizeInBytes(), 0);
  });

  test('多次暂存累加大小，clearAll 后归零', () async {
    final source = File('${tempRoot.path}/shot.png');
    await source.writeAsBytes(List<int>.filled(300, 1));
    final store = DeviceUploadFileStore(
      documentsDirectory: () async => tempRoot,
    );

    await store.stage(
      PickedImage(path: source.path, fileName: 'shot.png', sizeBytes: 300),
    );
    await store.stage(
      PickedImage(path: source.path, fileName: 'shot.png', sizeBytes: 300),
    );
    expect(await store.sizeInBytes(), 600);

    await store.clearAll();
    expect(await store.sizeInBytes(), 0);
    expect(
      await Directory('${tempRoot.path}/uploads').list().isEmpty,
      isTrue,
    );
  });
}
