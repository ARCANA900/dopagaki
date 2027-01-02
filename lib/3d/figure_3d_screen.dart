import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:image/image.dart' as img;
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:path_provider/path_provider.dart';

/// 1枚の写真からMiDaSの相対深度を推定し、前面深度メッシュ＋背面板のGLBを作る。
/// 単眼深度なので、隠れた背面を復元する完全な360度人体メッシュではない。
class Figure3DScreen extends StatefulWidget {
  const Figure3DScreen({super.key});

  @override
  State<Figure3DScreen> createState() => _Figure3DScreenState();
}

class _Figure3DScreenState extends State<Figure3DScreen> {
  static const _modelUrl =
      'https://huggingface.co/mlboydaisuke/midas-small-litert/resolve/main/midas_small_256_fp16.tflite';
  static const _modelName = 'midas_small_256_fp16.tflite';
  static const _grid = 64;
  bool _working = false;
  String _status = '写真を選択すると、端末内AIで奥行きを推定して3D化します。';
  String? _glbPath;
  double _progress = 0;

  Future<File> _getModelFile() async {
    final dir = await getApplicationSupportDirectory();
    final file = File('${dir.path}/$_modelName');
    if (await file.exists() && await file.length() > 30000000) return file;

    setState(() {
      _status = '初回のみAIモデル（約34MB）をダウンロードしています…';
      _progress = 0;
    });
    final temp = File('${file.path}.download');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 30);
    try {
      final request = await client.getUrl(Uri.parse(_modelUrl));
      request.followRedirects = true;
      request.headers.set(HttpHeaders.userAgentHeader, 'DopagakiMuseum/1.0');
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('AIモデルの取得に失敗しました（HTTP ${response.statusCode}）');
      }
      final total = response.contentLength;
      var received = 0;
      final sink = temp.openWrite();
      await for (final chunk in response) {
        sink.add(chunk);
        received += chunk.length;
        if (mounted && total > 0) {
          setState(() => _progress = received / total);
        }
      }
      await sink.flush();
      await sink.close();
      if (await temp.length() < 30000000) {
        throw const FormatException('AIモデルのファイルサイズが不正です。');
      }
      if (await file.exists()) await file.delete();
      return await temp.rename(file.path);
    } catch (_) {
      if (await temp.exists()) await temp.delete();
      rethrow;
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _createFigure() async {
    if (_working) return;
    var failureStage = '写真の選択';
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      withData: false,
    );
    if (picked == null || picked.files.isEmpty || picked.files.first.path == null) return;

    setState(() {
      _working = true;
      _progress = 0;
      _status = '写真を読み込んでいます…';
      _glbPath = null;
    });
    try {
      failureStage = '写真ファイルの読み込み';
      final source = File(picked.files.first.path!);
      final bytes = await source.readAsBytes();
      failureStage = '画像のデコード';
      final decoded = img.decodeImage(bytes);
      if (decoded == null) throw const FormatException('画像を読み込めませんでした。');
      failureStage = '画像のリサイズ';
      final resized = img.copyResize(decoded, width: 256, height: 256,
          interpolation: img.Interpolation.linear);

      failureStage = 'AIモデルの取得・保存';
      final modelFile = await _getModelFile();
      if (!mounted) return;
      setState(() => _status = '端末内AIで奥行きを推定しています…');

      failureStage = 'AIモデルの読み込み（Interpreter.fromFile）';
      final interpreter = Interpreter.fromFile(modelFile);
      try {
        // Allocate native tensors before invoking the interpreter. The model's
        // actual tensor layout is inspected instead of assuming NHWC.
        failureStage = 'AIテンソルの初期化（allocateTensors）';
        interpreter.allocateTensors();
        failureStage = 'AI入出力テンソル情報の取得';
        final inputTensor = interpreter.getInputTensor(0);
        final outputTensor = interpreter.getOutputTensor(0);
        final inputShape = inputTensor.shape;
        final outputShape = outputTensor.shape;
        if (inputShape.length != 4 || inputShape[0] != 1) {
          throw StateError('未対応のAI入力形状です: $inputShape');
        }
        final isNchw = inputShape[1] == 3 && inputShape[3] != 3;
        final isNhwc = inputShape[3] == 3;
        if (!isNchw && !isNhwc) {
          throw StateError('AI入力のRGB配置を判定できません: $inputShape');
        }
        final inputHeight = isNchw ? inputShape[2] : inputShape[1];
        final inputWidth = isNchw ? inputShape[3] : inputShape[2];
        if (inputHeight <= 0 || inputWidth <= 0) {
          throw StateError('AI入力サイズが不正です: $inputShape');
        }
        final modelImage = img.copyResize(
          decoded,
          width: inputWidth,
          height: inputHeight,
          interpolation: img.Interpolation.linear,
        );
        failureStage = 'AI入力データの準備';
        final inputValues = <double>[];
        if (isNchw) {
          for (var channel = 0; channel < 3; channel++) {
            for (var y = 0; y < inputHeight; y++) {
              for (var x = 0; x < inputWidth; x++) {
                final pixel = modelImage.getPixel(x, y);
                final value = channel == 0 ? pixel.r : (channel == 1 ? pixel.g : pixel.b);
                final mean = channel == 0 ? 0.485 : (channel == 1 ? 0.456 : 0.406);
                final std = channel == 0 ? 0.229 : (channel == 1 ? 0.224 : 0.225);
                inputValues.add((value / 255.0 - mean) / std);
              }
            }
          }
        } else {
          for (var y = 0; y < inputHeight; y++) {
            for (var x = 0; x < inputWidth; x++) {
              final pixel = modelImage.getPixel(x, y);
              inputValues.add((pixel.r / 255.0 - 0.485) / 0.229);
              inputValues.add((pixel.g / 255.0 - 0.456) / 0.224);
              inputValues.add((pixel.b / 255.0 - 0.406) / 0.225);
            }
          }
        }
        failureStage = 'AI入出力バッファの構築';
        final input = _buildTensor(inputShape, inputValues);
        final outputCount = outputShape.fold<int>(1, (a, b) => a * b);
        final output = _buildTensor(outputShape, List<double>.filled(outputCount, 0));
        failureStage = 'AI推論の実行（Interpreter.run）';
        interpreter.run(input, output);
        failureStage = 'AI推論結果の読み取り';
        final outputValues = _flattenTensor(output);
        if (outputValues.length != outputCount || outputCount < 256 * 256) {
          throw StateError('AI出力サイズが不正です: $outputShape');
        }
        // MiDaS output may be [1,H,W], [1,1,H,W], or [1,H,W,1].
        final spatialDimensions = outputShape.where((dimension) => dimension > 1).toList();
        if (spatialDimensions.length < 2 ||
            spatialDimensions[spatialDimensions.length - 2] * spatialDimensions.last != 256 * 256) {
          throw StateError('未対応のAI出力形状です: $outputShape');
        }
        failureStage = '奥行きデータの整形・正規化';
        final rawDepth = List.generate(256, (y) => List.generate(256, (x) {
          return outputValues[y * 256 + x];
        }));
        final depth = rawDepth;
        var minDepth = double.infinity;
        var maxDepth = -double.infinity;
        for (final row in depth) {
          for (final value in row) {
            if (value.isFinite) {
              minDepth = math.min(minDepth, value).toDouble();
              maxDepth = math.max(maxDepth, value).toDouble();
            }
          }
        }
        if (!minDepth.isFinite || maxDepth - minDepth < 1e-6) {
          throw StateError('AIの奥行き推定結果が不正です。');
        }
        final normalized = List.generate(256, (y) => List.generate(256, (x) {
          final value = depth[y][x];
          return value.isFinite ? ((value - minDepth) / (maxDepth - minDepth)).clamp(0.0, 1.0).toDouble() : 0.0;
        }));
        if (!mounted) return;
        setState(() => _status = '3DメッシュとGLBデータを生成しています…');
        failureStage = '3Dモデル（GLB）の書き出し';
        final appDir = await getApplicationDocumentsDirectory();
        final out = File('${appDir.path}/figure_${DateTime.now().millisecondsSinceEpoch}.glb');
        await _writeGlb(out, resized, normalized);
        failureStage = '生成した3Dモデルの画面表示';
        _glbPath = out.path;
        _status = '3Dモデルを作成しました。ドラッグで回転、ピンチで拡大できます。';
      } finally {
        interpreter.close();
      }
    } catch (e, stackTrace) {
      debugPrint('3D generation failed at [$failureStage]: $e\n$stackTrace');
      _status = '作成できませんでした\n失敗箇所：$failureStage\nエラー：$e';
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  dynamic _buildTensor(List<int> shape, List<double> values, [int dimension = 0, int offset = 0]) {
    if (dimension == shape.length - 1) {
      final end = offset + shape[dimension];
      return values.sublist(offset, end);
    }
    final stride = shape.skip(dimension + 1).fold<int>(1, (a, b) => a * b);
    return List.generate(shape[dimension], (i) =>
        _buildTensor(shape, values, dimension + 1, offset + i * stride));
  }

  List<double> _flattenTensor(dynamic value) {
    final result = <double>[];
    void visit(dynamic item) {
      if (item is num) {
        result.add(item.toDouble());
      } else if (item is List) {
        for (final child in item) {
          visit(child);
        }
      } else {
        throw StateError('AI出力に数値以外の値が含まれています。');
      }
    }
    visit(value);
    return result;
  }

  Future<void> _writeGlb(File file, img.Image image, List<List<double>> depth) async {
    final frontIndices = <int>[];
    final backIndices = <int>[];
    final n = _grid + 1;
    final minZ = 0.035;
    final depthScale = 0.34;
    final sampled = List.generate(n, (y) => List.generate(n, (x) {
      final sx = (x * 255 / _grid).round();
      final sy = (y * 255 / _grid).round();
      return depth[sy][sx];
    }));

    final posData = BytesBuilder(copy: false);
    final uvData = BytesBuilder(copy: false);
    final backData = BytesBuilder(copy: false);
    void f32(BytesBuilder b, double v) {
      final d = ByteData(4)..setFloat32(0, v, Endian.little);
      b.add(d.buffer.asUint8List());
    }
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        final px = x / _grid;
        final py = y / _grid;
        f32(posData, px - 0.5);
        f32(posData, 0.5 - py);
        f32(posData, minZ + sampled[y][x] * depthScale);
        f32(uvData, px);
        f32(uvData, 1.0 - py);
        f32(backData, px - 0.5);
        f32(backData, 0.5 - py);
        f32(backData, -0.08);
      }
    }
    for (var y = 0; y < _grid; y++) {
      for (var x = 0; x < _grid; x++) {
        final a = y * n + x;
        final b = a + 1;
        final c = a + n;
        final d = c + 1;
        frontIndices.addAll([a, c, b, b, c, d]);
        backIndices.addAll([a, b, c, b, d, c]);
      }
    }
    final frontIndexBytes = BytesBuilder(copy: false);
    final backIndexBytes = BytesBuilder(copy: false);
    for (final i in frontIndices) {
      frontIndexBytes.addByte(i & 255);
      frontIndexBytes.addByte((i >> 8) & 255);
    }
    for (final i in backIndices) {
      backIndexBytes.addByte(i & 255);
      backIndexBytes.addByte((i >> 8) & 255);
    }
    final png = Uint8List.fromList(img.encodePng(image));

    final binary = BytesBuilder(copy: false);
    final views = <Map<String, dynamic>>[];
    void addView(Uint8List data, {int? target}) {
      while (binary.length % 4 != 0) { binary.addByte(0); }
      final offset = binary.length;
      binary.add(data);
      views.add({
        'buffer': 0,
        'byteOffset': offset,
        'byteLength': data.length,
        if (target != null) 'target': target,
      });
    }
    addView(posData.toBytes(), target: 34962);
    addView(uvData.toBytes(), target: 34962);
    addView(frontIndexBytes.toBytes(), target: 34963);
    addView(backData.toBytes(), target: 34962);
    addView(backIndexBytes.toBytes(), target: 34963);
    final pngView = views.length;
    addView(png);

    final json = <String, dynamic>{
      'asset': {'version': '2.0', 'generator': 'Dopagaki On-device Figure Builder'},
      'scene': 0,
      'scenes': [{'nodes': [0]}],
      'nodes': [{'mesh': 0, 'name': 'PhotoDepthFigure'}],
      'meshes': [{'primitives': [
        {'attributes': {'POSITION': 0, 'TEXCOORD_0': 1}, 'indices': 2, 'material': 0},
        {'attributes': {'POSITION': 3}, 'indices': 4, 'material': 1},
      ]}],
      'materials': [
        {'pbrMetallicRoughness': {'baseColorTexture': {'index': 0}, 'metallicFactor': 0.0, 'roughnessFactor': 0.82}, 'doubleSided': true},
        {'pbrMetallicRoughness': {'baseColorFactor': [0.12, 0.12, 0.16, 1], 'metallicFactor': 0.0, 'roughnessFactor': 1.0}, 'doubleSided': true},
      ],
      'textures': [{'sampler': 0, 'source': 0}],
      'samplers': [{'magFilter': 9729, 'minFilter': 9729, 'wrapS': 33071, 'wrapT': 33071}],
      'images': [{'bufferView': pngView, 'mimeType': 'image/png'}],
      'buffers': [{'byteLength': binary.length}],
      'bufferViews': views,
      'accessors': [
        {'bufferView': 0, 'componentType': 5126, 'count': n * n, 'type': 'VEC3', 'min': [-0.5, -0.5, minZ], 'max': [0.5, 0.5, minZ + depthScale]},
        {'bufferView': 1, 'componentType': 5126, 'count': n * n, 'type': 'VEC2'},
        {'bufferView': 2, 'componentType': 5123, 'count': frontIndices.length, 'type': 'SCALAR'},
        {'bufferView': 3, 'componentType': 5126, 'count': n * n, 'type': 'VEC3'},
        {'bufferView': 4, 'componentType': 5123, 'count': backIndices.length, 'type': 'SCALAR'},
      ],
    };
    final jsonBytes = Uint8List.fromList(utf8.encode(jsonEncode(json)));
    final jsonPadded = BytesBuilder(copy: false)..add(jsonBytes);
    while (jsonPadded.length % 4 != 0) { jsonPadded.addByte(0x20); }
    final binBytes = binary.toBytes();
    final binPadded = BytesBuilder(copy: false)..add(binBytes);
    while (binPadded.length % 4 != 0) { binPadded.addByte(0); }
    final j = jsonPadded.toBytes();
    final b = binPadded.toBytes();
    final total = 12 + 8 + j.length + 8 + b.length;
    final out = BytesBuilder(copy: false);
    final header = ByteData(12)
      ..setUint32(0, 0x46546C67, Endian.little)
      ..setUint32(4, 2, Endian.little)
      ..setUint32(8, total, Endian.little);
    out.add(header.buffer.asUint8List());
    final jsonHeader = ByteData(8)
      ..setUint32(0, j.length, Endian.little)
      ..setUint32(4, 0x4E4F534A, Endian.little);
    out.add(jsonHeader.buffer.asUint8List());
    out.add(j);
    final binHeader = ByteData(8)
      ..setUint32(0, b.length, Endian.little)
      ..setUint32(4, 0x004E4942, Endian.little);
    out.add(binHeader.buffer.asUint8List());
    out.add(b);
    await file.writeAsBytes(out.toBytes(), flush: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D16),
      appBar: AppBar(
        title: const Text('3Dフィギュア化'),
        backgroundColor: const Color(0xFF171725),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _glbPath == null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.view_in_ar, size: 88, color: Color(0xFF00E5FF)),
                            const SizedBox(height: 18),
                            const Text('写真から奥行きのある3Dモデルを作成',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 10),
                            Text(_status, textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white70, height: 1.5)),
                            if (_working && _progress > 0) ...[
                              const SizedBox(height: 16),
                              LinearProgressIndicator(value: _progress),
                            ],
                          ],
                        ),
                      ),
                    )
                  : ModelViewer(
                      key: ValueKey(_glbPath),
                      src: 'file://$_glbPath',
                      alt: '生成した3Dモデル',
                      ar: false,
                      autoRotate: true,
                      cameraControls: true,
                      disableZoom: false,
                      backgroundColor: const Color(0xFF0D0D16),
                    ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              decoration: const BoxDecoration(color: Color(0xFF171725)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_glbPath != null)
                    Text(_status, style: const TextStyle(color: Colors.white70, fontSize: 12),
                        textAlign: TextAlign.center),
                  if (_working && _progress > 0) ...[
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: _progress),
                  ],
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: _working ? null : _createFigure,
                    icon: _working
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(_working ? '処理中…' : (_glbPath == null ? '写真を選択して3D化' : '別の写真で作成')),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF00B8C8),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('AIモデルは初回のみ取得します。推定・3D生成は端末内で実行します。背面は補助板で、実物の背面形状を復元するものではありません。',
                      style: TextStyle(color: Colors.white54, fontSize: 10.5, height: 1.4),
                      textAlign: TextAlign.center),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
