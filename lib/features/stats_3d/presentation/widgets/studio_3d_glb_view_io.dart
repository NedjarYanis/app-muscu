import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/muscle_group.dart';
import '../studio_3d_bridge.dart';

/// Native iOS / Android / Desktop implementation powered by `InAppWebView` and
/// offline `model_viewer.min.js` (bundled via `flutter_3d_controller`) + offline
/// Google Draco decoder (`assets/models/draco/`).
class Studio3dGlbViewImpl extends StatefulWidget {
  const Studio3dGlbViewImpl({
    super.key,
    required this.viewerId,
    required this.assetPath,
    required this.materialScript,
    this.animationName,
    this.isPlaying = false,
    this.timeScale = 0.5,
    this.seekSeconds,
    this.seekNonce = 0,
    required this.cameraOrbit,
    required this.cameraTarget,
    required this.fieldOfView,
    required this.autoRotate,
    required this.orbitNonce,
    this.onMuscleTapped,
  });

  final String viewerId;
  final String assetPath;
  final String materialScript;
  final String? animationName;
  final bool isPlaying;
  final double timeScale;
  final double? seekSeconds;
  final int seekNonce;
  final String cameraOrbit;
  final String cameraTarget;
  final String fieldOfView;
  final bool autoRotate;
  final int orbitNonce;
  final ValueChanged<MuscleGroup>? onMuscleTapped;

  @override
  State<Studio3dGlbViewImpl> createState() => _Studio3dGlbViewImplState();
}

class _Studio3dGlbViewImplState extends State<Studio3dGlbViewImpl> {
  static Uint8List? _cachedModelViewerJs;
  static Uint8List? _cachedDracoWrapperJs;
  static Uint8List? _cachedDracoWasm;
  static final Map<String, Uint8List> _cachedGlbs = {};

  HttpServer? _server;
  String? _serverUrl;
  InAppWebViewController? _webViewController;
  bool _modelLoaded = false;
  bool _disposed = false;
  String? _loadError;

  final Set<Factory<OneSequenceGestureRecognizer>> _gestureRecognizers = {
    Factory<EagerGestureRecognizer>(EagerGestureRecognizer.new),
  };

  @override
  void initState() {
    super.initState();
    unawaited(_startLocalServer());
  }

  @override
  void didUpdateWidget(covariant Studio3dGlbViewImpl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath) {
      _modelLoaded = false;
      _loadError = null;
      unawaited(_reloadAsset());
      return;
    }
    if (!_modelLoaded || _webViewController == null) return;

    if (oldWidget.materialScript != widget.materialScript) {
      unawaited(_eval(widget.materialScript));
    }
    if (oldWidget.animationName != widget.animationName ||
        oldWidget.isPlaying != widget.isPlaying ||
        oldWidget.timeScale != widget.timeScale ||
        oldWidget.seekNonce != widget.seekNonce) {
      final seek = oldWidget.seekNonce != widget.seekNonce
          ? widget.seekSeconds
          : null;
      unawaited(_syncAnimation(seekSeconds: seek));
    }
    if (oldWidget.fieldOfView != widget.fieldOfView ||
        oldWidget.autoRotate != widget.autoRotate ||
        oldWidget.orbitNonce != widget.orbitNonce) {
      final orbit = oldWidget.orbitNonce != widget.orbitNonce
          ? widget.cameraOrbit
          : null;
      unawaited(
        _eval(
          GlbSceneBridge.buildCameraScript(
            viewerId: widget.viewerId,
            cameraOrbit: orbit,
            fieldOfView: widget.fieldOfView,
            autoRotate: widget.autoRotate,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _disposed = true;
    final ctrl = _webViewController;
    _webViewController = null;
    if (ctrl != null) {
      ctrl.removeJavaScriptHandler(handlerName: 'onModelLoaded');
      ctrl.removeJavaScriptHandler(handlerName: 'onModelError');
      ctrl.removeJavaScriptHandler(handlerName: 'onMuscleTap');
    }
    final srv = _server;
    _server = null;
    if (srv != null) {
      unawaited(srv.close(force: true));
    }
    super.dispose();
  }

  Future<Uint8List> _loadAssetBytes(String path) async {
    final data = await rootBundle.load(path);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  Future<void> _ensureStaticAssetsLoaded() async {
    _cachedModelViewerJs ??= await _loadAssetBytes(
      'packages/flutter_3d_controller/assets/model_viewer.min.js',
    );
    _cachedDracoWrapperJs ??= await _loadAssetBytes(
      Studio3dModelRegistry.dracoWasmWrapper,
    );
    _cachedDracoWasm ??= await _loadAssetBytes(
      Studio3dModelRegistry.dracoDecoderWasm,
    );
    if (!_cachedGlbs.containsKey(widget.assetPath)) {
      _cachedGlbs[widget.assetPath] = await _loadAssetBytes(widget.assetPath);
    }
  }

  Future<void> _reloadAsset() async {
    try {
      await _ensureStaticAssetsLoaded();
      if (_disposed || !mounted) return;
      await _webViewController?.reload();
    } catch (e) {
      if (!_disposed && mounted) {
        setState(() => _loadError = 'Erreur chargement 3D : $e');
      }
    }
  }

  Future<void> _startLocalServer() async {
    try {
      await _ensureStaticAssetsLoaded();
      if (_disposed || !mounted) return;

      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      if (_disposed || !mounted) {
        await server.close(force: true);
        return;
      }
      _server = server;
      final port = server.port;
      _serverUrl = 'http://127.0.0.1:$port/';

      server.listen((HttpRequest request) async {
        final res = request.response;
        try {
          final path = request.uri.path;
          if (path == '/' || path == '/index.html') {
            final html = _buildHtml();
            res.headers.contentType = ContentType.html;
            res.add(utf8.encode(html));
          } else if (path == '/model_viewer.min.js') {
            res.headers.contentType = ContentType(
              'application',
              'javascript',
              charset: 'utf-8',
            );
            res.add(_cachedModelViewerJs!);
          } else if (path == '/draco/draco_wasm_wrapper.js') {
            res.headers.contentType = ContentType(
              'application',
              'javascript',
              charset: 'utf-8',
            );
            res.add(_cachedDracoWrapperJs!);
          } else if (path == '/draco/draco_decoder.wasm') {
            res.headers.contentType = ContentType('application', 'wasm');
            res.add(_cachedDracoWasm!);
          } else if (path == '/model.glb') {
            final bytes = _cachedGlbs[widget.assetPath];
            if (bytes == null) {
              res.statusCode = HttpStatus.notFound;
            } else {
              res.headers.contentType = ContentType('model', 'gltf-binary');
              res.add(bytes);
            }
          } else {
            res.statusCode = HttpStatus.notFound;
          }
        } catch (e) {
          if (kDebugMode) {
            debugPrint('Studio3dGlbView loopback server error: $e');
          }
        } finally {
          try {
            await res.close();
          } catch (_) {
            // Request already aborted during dispose.
          }
        }
      });

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      if (!_disposed && mounted) {
        setState(
          () => _loadError = 'Impossible d\'initialiser la scène 3D : $e',
        );
      }
    }
  }

  Future<void> _eval(String js) async {
    final ctrl = _webViewController;
    if (_disposed || ctrl == null) return;
    try {
      await ctrl.evaluateJavascript(source: js);
    } catch (_) {
      // WebView may be detaching during tab transitions.
    }
  }

  Future<void> _syncAnimation({double? seekSeconds}) async {
    final animName = widget.animationName;
    if (animName == null || animName.isEmpty) return;
    await _eval(
      GlbSceneBridge.buildAnimationControlScript(
        viewerId: widget.viewerId,
        animationName: animName,
        isPlaying: widget.isPlaying,
        timeScale: widget.timeScale,
        seekSeconds: seekSeconds,
      ),
    );
  }

  Future<void> _onModelLoaded() async {
    if (_disposed || !mounted) return;
    setState(() => _modelLoaded = true);
    await _eval(widget.materialScript);
    await _syncAnimation(seekSeconds: widget.seekSeconds);
    await _eval(
      GlbSceneBridge.buildCameraScript(
        viewerId: widget.viewerId,
        cameraOrbit: widget.cameraOrbit,
        fieldOfView: widget.fieldOfView,
        autoRotate: widget.autoRotate,
      ),
    );
  }

  String _buildHtml() {
    final vid = htmlEscape.convert(widget.viewerId);
    final orbit = htmlEscape.convert(widget.cameraOrbit);
    final target = htmlEscape.convert(widget.cameraTarget);
    final fov = htmlEscape.convert(widget.fieldOfView);
    final autoRotAttr = widget.autoRotate ? ' auto-rotate' : '';
    final animAttr = widget.animationName != null
        ? ' animation-name="${htmlEscape.convert(widget.animationName!)}"'
        : '';

    return '''
<!doctype html>
<html lang="fr">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no" />
  <style>
    html, body {
      margin: 0;
      padding: 0;
      width: 100%;
      height: 100%;
      overflow: hidden;
      background: transparent;
      -webkit-user-select: none;
      user-select: none;
    }
    model-viewer {
      width: 100%;
      height: 100%;
      background-color: transparent;
      --poster-color: transparent;
      --progress-bar-height: 2px;
      --progress-bar-color: #1D1D1F;
    }
  </style>
  <script>
    self.ModelViewerElement = self.ModelViewerElement || {};
    self.ModelViewerElement.dracoDecoderLocation = '/draco/';
  </script>
  <script type="module" src="/model_viewer.min.js"></script>
</head>
<body>
  <model-viewer
    id="$vid"
    src="/model.glb"
    camera-controls
    disable-pan
    interaction-prompt="none"
    shadow-intensity="0.55"
    shadow-softness="0.90"
    exposure="1.05"
    environment-image="neutral"
    camera-orbit="$orbit"
    camera-target="$target"
    field-of-view="$fov"
    min-field-of-view="18deg"
    max-field-of-view="46deg"
    min-camera-orbit="auto 35deg 75%"
    max-camera-orbit="auto 115deg 155%"
    rotation-per-second="24deg"$autoRotAttr$animAttr
  ></model-viewer>
  <script>
    (function() {
      const mv = document.getElementById(${jsonEncode(widget.viewerId)});
      if (!mv) return;

      mv.addEventListener('load', () => {
        if (window.flutter_inappwebview && window.flutter_inappwebview.callHandler) {
          window.flutter_inappwebview.callHandler('onModelLoaded', true);
        }
      });

      mv.addEventListener('error', (ev) => {
        if (window.flutter_inappwebview && window.flutter_inappwebview.callHandler) {
          window.flutter_inappwebview.callHandler('onModelError', String(ev && ev.detail ? ev.detail.type : 'load_error'));
        }
      });

      let downX = 0, downY = 0;
      mv.addEventListener('pointerdown', (e) => { downX = e.clientX; downY = e.clientY; });
      mv.addEventListener('pointerup', (e) => {
        const dx = Math.abs(e.clientX - downX);
        const dy = Math.abs(e.clientY - downY);
        if (dx < 8 && dy < 8 && typeof mv.materialFromPoint === 'function') {
          const mat = mv.materialFromPoint(e.clientX, e.clientY);
          if (mat && mat.name && window.flutter_inappwebview && window.flutter_inappwebview.callHandler) {
            window.flutter_inappwebview.callHandler('onMuscleTap', mat.name);
          }
        }
      });
    })();
  </script>
</body>
</html>
''';
  }

  @override
  Widget build(BuildContext context) {
    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _loadError!,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      );
    }

    final url = _serverUrl;
    if (url == null) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2.2));
    }

    return Stack(
      children: [
        Positioned.fill(
          child: InAppWebView(
            initialUrlRequest: URLRequest(url: WebUri(url)),
            gestureRecognizers: _gestureRecognizers,
            initialSettings: InAppWebViewSettings(
              transparentBackground: true,
              supportZoom: false,
              disableHorizontalScroll: true,
              disableVerticalScroll: true,
              useShouldOverrideUrlLoading: false,
              allowsInlineMediaPlayback: true,
              mediaPlaybackRequiresUserGesture: false,
            ),
            onWebViewCreated: (controller) {
              _webViewController = controller;
              controller.addJavaScriptHandler(
                handlerName: 'onModelLoaded',
                callback: (_) {
                  unawaited(_onModelLoaded());
                  return null;
                },
              );
              controller.addJavaScriptHandler(
                handlerName: 'onModelError',
                callback: (args) {
                  if (!_disposed && mounted) {
                    setState(() {
                      _loadError =
                          'Erreur rendu 3D : ${args.isNotEmpty ? args.first : "inconnue"}';
                    });
                  }
                  return null;
                },
              );
              controller.addJavaScriptHandler(
                handlerName: 'onMuscleTap',
                callback: (args) {
                  if (args.isEmpty) return null;
                  final key = args.first.toString();
                  final muscle = MuscleGroup.fromKey(key);
                  if (muscle != null && !_disposed && mounted) {
                    widget.onMuscleTapped?.call(muscle);
                  }
                  return null;
                },
              );
            },
            onLoadStop: (_, _) {
              // Ensure material tint applies even if model-viewer fired early.
              if (_modelLoaded) {
                unawaited(_eval(widget.materialScript));
              }
            },
          ),
        ),
        if (!_modelLoaded)
          const Positioned.fill(
            child: IgnorePointer(
              child: Center(child: CircularProgressIndicator(strokeWidth: 2.2)),
            ),
          ),
      ],
    );
  }
}
