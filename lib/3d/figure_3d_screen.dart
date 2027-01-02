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
  static const _grid = 128;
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
      final source = File(picked.files.first.path!);
      final bytes = await source.readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) throw const FormatException('画像を読み込めませんでした。');
      final resized = img.copyResize(decoded, width: 256, height: 256,
          interpolation: img.Interpolation.linear);

      final modelFile = await _getModelFile();
      if (!mounted) return;
      setState(() => _status = '端末内AIで奥行きを推定しています…');

      // This MiDaS model is published for LiteRT CompiledModel. Use the
      // GPU-first policy and retry with the CPU if GPU inference itself fails.
      CompiledModel? model;
      try {
        final initialModel = CompiledModel.fromFileWithConfig(
          modelFile.path,
          config: const CompiledModelConfig.auto(),
        );
        model = initialModel;
        final inputBytes = initialModel.inputByteSizes;
        final outputBytes = initialModel.outputByteSizes;
        if (initialModel.inputCount != 1 || initialModel.outputCount != 1 ||
            inputBytes.length != 1 || outputBytes.length != 1 ||
            inputBytes.single != 256 * 256 * 3 * 4 ||
            outputBytes.single != 256 * 256 * 4) {
          throw StateError(
            'MiDaSモデルの入出力サイズが想定と異なります: '
            'input=$inputBytes, output=$outputBytes',
          );
        }

        final modelImage = img.copyResize(
          decoded,
          width: 256,
          height: 256,
          interpolation: img.Interpolation.linear,
        );
        final inputValues = Float32List(256 * 256 * 3);
        var inputOffset = 0;
        for (var y = 0; y < 256; y++) {
          for (var x = 0; x < 256; x++) {
            final pixel = modelImage.getPixel(x, y);
            inputValues[inputOffset++] = (pixel.r / 255.0 - 0.485) / 0.229;
            inputValues[inputOffset++] = (pixel.g / 255.0 - 0.456) / 0.224;
            inputValues[inputOffset++] = (pixel.b / 255.0 - 0.406) / 0.225;
          }
        }

        List<Float32List> outputs;
        try {
          outputs = initialModel.run([inputValues]);
        } catch (_) {
          // A GPU driver can compile successfully but fail during dispatch.
          // Retry once on CPU only when the selected model actually used GPU.
          if (!initialModel.accelerators.contains(Accelerator.gpu)) rethrow;
          initialModel.close();
          model = null;
          final cpuModel = CompiledModel.fromFile(
            modelFile.path,
            accelerators: const {Accelerator.cpu},
          );
          model = cpuModel;
          outputs = cpuModel.run([inputValues]);
        }
        if (outputs.length != 1 || outputs.single.length != 256 * 256) {
          throw StateError('AI出力サイズが不正です。');
        }
        final outputValues = outputs.single;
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
        final appDir = await getApplicationDocumentsDirectory();
        final out = File('${appDir.path}/figure_${DateTime.now().millisecondsSinceEpoch}.glb');
        await _writeGlb(out, resized, normalized);
        _glbPath = out.path;
        _status = '疑似3Dフィギュアを作成しました。ドラッグで回転、ピンチで拡大できます。';
      } finally {
        model?.close();
      }
    } catch (e) {
      _status = '作成できませんでした：$e';
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  List<bool> _buildForegroundMask(
    img.Image image,
    List<List<double>> depth,
  ) {
    const width = 256;
    const height = 256;
    var hasTransparency = false;
    for (var y = 0; y < height && !hasTransparency; y++) {
      for (var x = 0; x < width; x++) {
        if (image.getPixel(x, y).a < 250) {
          hasTransparency = true;
          break;
        }
      }
    }

    if (hasTransparency) {
      final mask = List<bool>.generate(width * height, (index) {
        final x = index % width;
        final y = index ~/ width;
        return image.getPixel(x, y).a > 12;
      });
      _validateForegroundMask(mask);
      return mask;
    }

    // Prefer a connected, flat-colour background removal for illustrations
    // and product photos. Only use it when the four corners agree.
    final cornerColors = <List<double>>[];
    for (final point in const [
      [0, 0],
      [255, 0],
      [0, 255],
      [255, 255],
    ]) {
      var r = 0.0;
      var g = 0.0;
      var b = 0.0;
      var count = 0;
      for (var dy = 0; dy < 6; dy++) {
        for (var dx = 0; dx < 6; dx++) {
          final x = point[0] == 0 ? dx : 255 - dx;
          final y = point[1] == 0 ? dy : 255 - dy;
          final pixel = image.getPixel(x, y);
          r += pixel.r / 255.0;
          g += pixel.g / 255.0;
          b += pixel.b / 255.0;
          count++;
        }
      }
      cornerColors.add([r / count, g / count, b / count]);
    }
    final background = List<double>.generate(3, (channel) =>
        cornerColors.map((color) => color[channel]).reduce((a, b) => a + b) / 4);
    double colorDistance(img.Pixel pixel) {
      final dr = pixel.r / 255.0 - background[0];
      final dg = pixel.g / 255.0 - background[1];
      final db = pixel.b / 255.0 - background[2];
      return math.sqrt(dr * dr + dg * dg + db * db);
    }
    final cornersAgree = cornerColors.every((color) {
      final dr = color[0] - background[0];
      final dg = color[1] - background[1];
      final db = color[2] - background[2];
      return math.sqrt(dr * dr + dg * dg + db * db) < 0.16;
    });

    if (cornersAgree) {
      final mask = _floodBackgroundMask((x, y) =>
          colorDistance(image.getPixel(x, y)) < 0.22);
      _validateForegroundMask(mask);
      return mask;
    }

    // For non-uniform photo backgrounds, use the border's MiDaS depth as a
    // conservative background estimate instead of cutting by colour.
    final borderDepth = <double>[];
    for (var x = 0; x < width; x++) {
      borderDepth.add(depth[0][x]);
      borderDepth.add(depth[height - 1][x]);
    }
    for (var y = 1; y < height - 1; y++) {
      borderDepth.add(depth[y][0]);
      borderDepth.add(depth[y][width - 1]);
    }
    borderDepth.sort();
    final backgroundDepth = borderDepth[borderDepth.length ~/ 2];
    final threshold = backgroundDepth + 0.07;
    final mask = _floodBackgroundMask(
      (x, y) => depth[y][x] <= threshold,
    );
    _validateForegroundMask(mask);
    return mask;
  }

  List<bool> _floodBackgroundMask(bool Function(int x, int y) isBackground) {
    const width = 256;
    const height = 256;
    final visited = List<bool>.filled(width * height, false);
    final queue = <int>[];

    void addIfBackground(int x, int y) {
      final index = y * width + x;
      if (!visited[index] && isBackground(x, y)) {
        visited[index] = true;
        queue.add(index);
      }
    }

    for (var x = 0; x < width; x++) {
      addIfBackground(x, 0);
      addIfBackground(x, height - 1);
    }
    for (var y = 1; y < height - 1; y++) {
      addIfBackground(0, y);
      addIfBackground(width - 1, y);
    }

    var head = 0;
    while (head < queue.length) {
      final index = queue[head++];
      final x = index % width;
      final y = index ~/ width;
      if (x > 0) addIfBackground(x - 1, y);
      if (x + 1 < width) addIfBackground(x + 1, y);
      if (y > 0) addIfBackground(x, y - 1);
      if (y + 1 < height) addIfBackground(x, y + 1);
    }
    return visited.map((isBackground) => !isBackground).toList();
  }

  void _validateForegroundMask(List<bool> mask) {
    final foregroundPixels = mask.where((value) => value).length;
    if (foregroundPixels < 256 || foregroundPixels > mask.length * 0.96) {
      throw StateError(
        'フィギュアの輪郭を判別できません。背景が透過、または単色に近い画像を選択してください。',
      );
    }
  }

  Future<void> _writeGlb(
    File file,
    img.Image image,
    List<List<double>> depth,
  ) async {
    final foreground = _buildForegroundMask(image, depth);
    final n = _grid + 1;
    final vertexCount = n * n;
    const backZ = -0.08;
    const depthScale = 0.34;
    final frontPositions = List<List<double>>.generate(vertexCount, (index) {
      final x = index % n;
      final y = index ~/ n;
      final sx = (x * 255 / _grid).round();
      final sy = (y * 255 / _grid).round();
      return [
        x / _grid - 0.5,
        0.5 - y / _grid,
        0.035 + depth[sy][sx] * depthScale,
      ];
    });
    final backPositions = List<List<double>>.generate(vertexCount, (index) => [
      frontPositions[index][0],
      frontPositions[index][1],
      backZ,
    ]);
    final foregroundGrid = List<bool>.generate(vertexCount, (index) {
      final x = index % n;
      final y = index ~/ n;
      final sx = (x * 255 / _grid).round();
      final sy = (y * 255 / _grid).round();
      return foreground[sy * 256 + sx];
    });

    final frontIndices = <int>[];
    final backIndices = <int>[];
    final edgeCounts = <int, int>{};
    final edgePairs = <int, List<int>>{};
    void addBoundaryEdge(int a, int b) {
      final low = a < b ? a : b;
      final high = a < b ? b : a;
      final key = low * vertexCount + high;
      edgeCounts[key] = (edgeCounts[key] ?? 0) + 1;
      edgePairs[key] = [a, b];
    }

    void addTriangle(int a, int b, int c) {
      if (!foregroundGrid[a] || !foregroundGrid[b] || !foregroundGrid[c]) {
        return;
      }
      frontIndices.addAll([a, b, c]);
      backIndices.addAll([a, c, b]);
      addBoundaryEdge(a, b);
      addBoundaryEdge(b, c);
      addBoundaryEdge(c, a);
    }

    for (var y = 0; y < _grid; y++) {
      for (var x = 0; x < _grid; x++) {
        final a = y * n + x;
        final b = a + 1;
        final c = a + n;
        final d = c + 1;
        addTriangle(a, c, b);
        addTriangle(b, c, d);
      }
    }
    if (frontIndices.isEmpty) {
      throw StateError('フィギュアの立体メッシュを生成できませんでした。');
    }

    final posData = BytesBuilder(copy: false);
    final uvData = BytesBuilder(copy: false);
    final backData = BytesBuilder(copy: false);
    final sideData = BytesBuilder(copy: false);
    final sideIndices = <int>[];
    void f32(BytesBuilder builder, double value) {
      final data = ByteData(4)..setFloat32(0, value, Endian.little);
      builder.add(data.buffer.asUint8List());
    }
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        final index = y * n + x;
        final front = frontPositions[index];
        final back = backPositions[index];
        f32(posData, front[0]);
        f32(posData, front[1]);
        f32(posData, front[2]);
        f32(uvData, x / _grid);
        f32(uvData, 1.0 - y / _grid);
        f32(backData, back[0]);
        f32(backData, back[1]);
        f32(backData, back[2]);
      }
    }

    for (final entry in edgeCounts.entries) {
      if (entry.value != 1) continue;
      final edge = edgePairs[entry.key]!;
      final frontA = frontPositions[edge[0]];
      final frontB = frontPositions[edge[1]];
      final backA = backPositions[edge[0]];
      final backB = backPositions[edge[1]];
      final base = sideIndices.length == 0 ? 0 : sideIndices.last + 1;
      for (final point in [frontA, frontB, backB, backA]) {
        f32(sideData, point[0]);
        f32(sideData, point[1]);
        f32(sideData, point[2]);
      }
      sideIndices.addAll([base, base + 1, base + 2, base, base + 2, base + 3]);
    }

    final frontIndexBytes = BytesBuilder(copy: false);
    final backIndexBytes = BytesBuilder(copy: false);
    final sideIndexBytes = BytesBuilder(copy: false);
    for (final index in frontIndices) {
      frontIndexBytes.addByte(index & 255);
      frontIndexBytes.addByte((index >> 8) & 255);
    }
    for (final index in backIndices) {
      backIndexBytes.addByte(index & 255);
      backIndexBytes.addByte((index >> 8) & 255);
    }
    for (final index in sideIndices) {
      final data = ByteData(4)..setUint32(0, index, Endian.little);
      sideIndexBytes.add(data.buffer.asUint8List());
    }

    final png = Uint8List.fromList(img.encodePng(image));
    final binary = BytesBuilder(copy: false);
    final views = <Map<String, dynamic>>[];
    void addView(Uint8List data, {int? target}) {
      while (binary.length % 4 != 0) {
        binary.addByte(0);
      }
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
    addView(sideData.toBytes(), target: 34962);
    addView(sideIndexBytes.toBytes(), target: 34963);
    final pngView = views.length;
    addView(png);

    final json = <String, dynamic>{
      'asset': {
        'version': '2.0',
        'generator': 'Dopagaki On-device Figure Builder',
      },
      'scene': 0,
      'scenes': [{'nodes': [0]}],
      'nodes': [{'mesh': 0, 'name': 'SilhouetteDepthFigure'}],
      'meshes': [
        {
          'primitives': [
            {
              'attributes': {'POSITION': 0, 'TEXCOORD_0': 1},
              'indices': 2,
              'material': 0,
            },
            {
              'attributes': {'POSITION': 3},
              'indices': 4,
              'material': 1,
            },
            {
              'attributes': {'POSITION': 5},
              'indices': 6,
              'material': 1,
            },
          ],
        },
      ],
      'materials': [
        {
          'pbrMetallicRoughness': {
            'baseColorTexture': {'index': 0},
            'metallicFactor': 0.0,
            'roughnessFactor': 0.82,
          },
          'doubleSided': true,
        },
        {
          'pbrMetallicRoughness': {
            'baseColorFactor': [0.12, 0.12, 0.16, 1],
            'metallicFactor': 0.0,
            'roughnessFactor': 1.0,
          },
          'doubleSided': true,
        },
      ],
      'textures': [{'sampler': 0, 'source': 0}],
      'samplers': [
        {
          'magFilter': 9729,
          'minFilter': 9729,
          'wrapS': 33071,
          'wrapT': 33071,
        },
      ],
      'images': [{'bufferView': pngView, 'mimeType': 'image/png'}],
      'buffers': [{'byteLength': binary.length}],
      'bufferViews': views,
      'accessors': [
        {
          'bufferView': 0,
          'componentType': 5126,
          'count': vertexCount,
          'type': 'VEC3',
          'min': [-0.5, -0.5, 0.035],
          'max': [0.5, 0.5, 0.375],
        },
        {
          'bufferView': 1,
          'componentType': 5126,
          'count': vertexCount,
          'type': 'VEC2',
        },
        {
          'bufferView': 2,
          'componentType': 5123,
          'count': frontIndices.length,
          'type': 'SCALAR',
        },
        {
          'bufferView': 3,
          'componentType': 5126,
          'count': vertexCount,
          'type': 'VEC3',
        },
        {
          'bufferView': 4,
          'componentType': 5123,
          'count': backIndices.length,
          'type': 'SCALAR',
        },
        {
          'bufferView': 5,
          'componentType': 5126,
          'count': sideIndices.isEmpty ? 0 : sideIndices.last + 1,
          'type': 'VEC3',
        },
        {
          'bufferView': 6,
          'componentType': 5125,
          'count': sideIndices.length,
          'type': 'SCALAR',
        },
      ],
    };
    final jsonBytes = Uint8List.fromList(utf8.encode(jsonEncode(json)));
    final jsonPadded = BytesBuilder(copy: false)..add(jsonBytes);
    while (jsonPadded.length % 4 != 0) {
      jsonPadded.addByte(0x20);
    }
    final binBytes = binary.toBytes();
    final binPadded = BytesBuilder(copy: false)..add(binBytes);
    while (binPadded.length % 4 != 0) {
      binPadded.addByte(0);
    }
    final jsonChunk = jsonPadded.toBytes();
    final binChunk = binPadded.toBytes();
    final totalLength = 12 + 8 + jsonChunk.length + 8 + binChunk.length;
    final output = BytesBuilder(copy: false);
    final header = ByteData(12)
      ..setUint32(0, 0x46546C67, Endian.little)
      ..setUint32(4, 2, Endian.little)
      ..setUint32(8, totalLength, Endian.little);
    output.add(header.buffer.asUint8List());
    final jsonHeader = ByteData(8)
      ..setUint32(0, jsonChunk.length, Endian.little)
      ..setUint32(4, 0x4E4F534A, Endian.little);
    output.add(jsonHeader.buffer.asUint8List());
    output.add(jsonChunk);
    final binaryHeader = ByteData(8)
      ..setUint32(0, binChunk.length, Endian.little)
      ..setUint32(4, 0x004E4942, Endian.little);
    output.add(binaryHeader.buffer.asUint8List());
    output.add(binChunk);
    await file.writeAsBytes(output.toBytes(), flush: true);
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
                  const Text('AIモデルは初回のみ取得します。推定・立体生成は端末内で実行します。背面形状は復元せず、輪郭に沿って厚みを付けた疑似3Dフィギュアです。透過画像または単色背景の画像が適しています。',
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
