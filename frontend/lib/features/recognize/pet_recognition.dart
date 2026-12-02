import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../app/env.dart';
import '../../app/providers.dart';
import '../../data/local/app_database.dart';
import '../../data/models/models.dart';

final petRecognitionProvider = Provider<PetRecognition>((ref) {
  final session = ref.watch(sessionControllerProvider).state;
  return PetRecognition(
    ref.watch(appDatabaseProvider),
    session.userId == null || session.familyId == null
        ? null
        : '${Env.apiBase}|${session.userId}|${session.familyId}',
  );
});

class RecognitionResult {
  const RecognitionResult({required this.message, this.pet});

  final String message;
  final Pet? pet;
}

class PetRecognition {
  PetRecognition(this._database, this._scope);

  static const modelVersion = 'mobilenet-v3-small-fp32-1024-v1';
  static const dimensions = 1024;
  static const _table = 'pet_recognition_cache';
  static const _channel = MethodChannel('petgrowth/image_embedding');
  static const _maxBytes = 10 * 1024 * 1024;
  static const _maxSamples = 20;

  final AppDatabase _database;
  final String? _scope;
  final _revisions = <int, int>{};

  List<PetSample> _samples(SamplePage page) =>
      page.list.take(_maxSamples).toList();

  Future<int> cachedSamples(Pet pet, SamplePage page) async {
    final row = await _read(pet.id, page.total);
    if (row == null || row['sample_ids'] != _sampleIds(_samples(page))) {
      return 0;
    }
    return _vectors(row).length ~/ dimensions;
  }

  Future<int> cachedPetCount(List<Pet> pets) async {
    var count = 0;
    for (final pet in pets.where((pet) => pet.recognizable).take(2)) {
      final row = await _read(pet.id, pet.sampleCount);
      if (row != null && _vectors(row).isNotEmpty) count++;
    }
    return count;
  }

  String _sampleIds(List<PetSample> samples) =>
      (samples.map((sample) => sample.id).toList()..sort()).join(',');

  Future<int> prepare(Pet pet, SamplePage page) async {
    final scope = _scope;
    final samples = _samples(page);
    if (scope == null || samples.length < page.sampleMinCount) {
      throw StateError('参考照片不足');
    }
    final revision = _revisions[pet.id] ?? 0;
    final data = Float32List(samples.length * dimensions);
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      for (var index = 0; index < samples.length; index++) {
        final vector = await _embed(await _sampleImage(samples[index], client));
        final offset = index * dimensions;
        data.setRange(offset, offset + dimensions, vector);
      }
    } finally {
      client.close(force: true);
    }
    if ((_revisions[pet.id] ?? 0) != revision) {
      throw StateError('参考照片已更新');
    }
    await _database.db.insert(_table, <String, Object>{
      'scope': scope,
      'pet_id': pet.id,
      'model_version': modelVersion,
      'sample_ids': _sampleIds(samples),
      'total_samples': page.total,
      'embeddings': data.buffer.asUint8List(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    return samples.length;
  }

  Future<void> invalidate(int petId) async {
    _revisions.update(petId, (value) => value + 1, ifAbsent: () => 1);
    final scope = _scope;
    if (scope == null) return;
    await _database.db.delete(
      _table,
      where: 'scope = ? AND pet_id = ?',
      whereArgs: [scope, petId],
    );
  }

  Future<RecognitionResult> suggest(
    String photoPath,
    List<Pet> pets, {
    RecognizeConfig? config,
  }) async {
    final minimum = config?.sampleMinCount ?? 5;
    final threshold = config?.threshold ?? 0.78;
    final minimumGap = config?.diffThreshold ?? 0.05;
    final candidates = pets
        .where((pet) => pet.recognizable && pet.sampleCount >= minimum)
        .take(math.max(0, math.min(config?.candidateLimit ?? 2, 2)))
        .toList();
    if (candidates.length < 2) {
      return RecognitionResult(message: '请为两只宠物分别登记至少 $minimum 张参考照，再生成本机特征。');
    }
    try {
      final referenceSets = <Float32List>[];
      for (final pet in candidates) {
        final row = await _read(pet.id, pet.sampleCount);
        final vectors = row == null ? Float32List(0) : _vectors(row);
        if (vectors.length < minimum * dimensions) {
          return RecognitionResult(message: '请在「${pet.name}」的识别样本页生成本机特征。');
        }
        referenceSets.add(vectors);
      }
      final query = await _embed(await File(photoPath).readAsBytes());
      final scores = referenceSets
          .map((set) => _averageSimilarity(query, set))
          .toList();
      final best = scores[0] >= scores[1] ? 0 : 1;
      final score = scores[best];
      if (score < threshold || score - scores[1 - best] < minimumGap) {
        return const RecognitionResult(message: '这张照片的归属无法确认，请手动选择宠物。');
      }
      return RecognitionResult(
        message: '建议归到${candidates[best].name}，请核对后确认。',
        pet: candidates[best],
      );
    } on Exception {
      return const RecognitionResult(message: '这张照片暂时无法识别，请手动选择宠物。');
    } on StateError {
      return const RecognitionResult(message: '本机识别特征暂不可用，请重新生成或手动选择宠物。');
    }
  }

  Future<Map<String, Object?>?> _read(int petId, int total) async {
    final scope = _scope;
    if (scope == null) return null;
    final rows = await _database.db.query(
      _table,
      where: 'scope = ? AND pet_id = ? AND model_version = ? AND total_samples = ?',
      whereArgs: [scope, petId, modelVersion, total],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Float32List _vectors(Map<String, Object?> row) {
    final data = row['embeddings'] as Uint8List;
    if (data.lengthInBytes % (dimensions * Float32List.bytesPerElement) != 0) {
      return Float32List(0);
    }
    return Uint8List.fromList(data).buffer.asFloat32List();
  }

  Future<Float32List> _embed(Uint8List image) async {
    final result = await _channel.invokeMethod<Float32List>('embed', image);
    if (result == null ||
        result.length != dimensions ||
        result.any((value) => !value.isFinite)) {
      throw StateError('模型返回了无效特征');
    }
    return result;
  }

  Future<Uint8List> _sampleImage(PetSample sample, HttpClient client) async {
    final path = sample.thumbUrl ?? sample.url;
    if (path.startsWith('assets/')) {
      final data = await rootBundle.load(path);
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    }
    final request = await client
        .getUrl(Uri.parse(path))
        .timeout(const Duration(seconds: 10));
    final response = await request.close().timeout(const Duration(seconds: 10));
    if (response.statusCode != HttpStatus.ok) throw HttpException('参考照下载失败');
    final data = BytesBuilder(copy: false);
    await for (final chunk in response.timeout(const Duration(seconds: 10))) {
      if (data.length + chunk.length > _maxBytes) throw HttpException('参考照过大');
      data.add(chunk);
    }
    return data.takeBytes();
  }

  double _averageSimilarity(Float32List query, Float32List references) {
    var sum = 0.0;
    for (var offset = 0; offset < references.length; offset += dimensions) {
      for (var index = 0; index < dimensions; index++) {
        sum += query[index] * references[offset + index];
      }
    }
    return (sum / (references.length ~/ dimensions))
        .clamp(-1.0, 1.0)
        .toDouble();
  }
}
