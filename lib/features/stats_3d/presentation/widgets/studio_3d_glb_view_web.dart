import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:material_ui/material_ui.dart';

import '../../domain/models/muscle_group.dart';

/// Flutter Web implementation using `HtmlElementView.fromTagName` and direct
/// typed JS interop on `<model-viewer>` (zero global registry retention and
/// zero `eval()` calls).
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
  JSObject? _el;
  JSFunction? _onLoad;
  bool _loaded = false;
  bool _disposed = false;

  void _configureElement(Object rawElement) {
    final el = rawElement as JSObject;
    _el = el;

    el.callMethod('setAttribute'.toJS, 'id'.toJS, widget.viewerId.toJS);
    el.callMethod(
      'setAttribute'.toJS,
      'src'.toJS,
      'assets/${widget.assetPath}'.toJS,
    );
    el.callMethod('setAttribute'.toJS, 'camera-controls'.toJS, ''.toJS);
    el.callMethod('setAttribute'.toJS, 'disable-pan'.toJS, ''.toJS);
    el.callMethod('setAttribute'.toJS, 'interaction-prompt'.toJS, 'none'.toJS);
    el.callMethod('setAttribute'.toJS, 'shadow-intensity'.toJS, '0.55'.toJS);
    el.callMethod('setAttribute'.toJS, 'shadow-softness'.toJS, '0.90'.toJS);
    el.callMethod('setAttribute'.toJS, 'exposure'.toJS, '1.05'.toJS);
    el.callMethod(
      'setAttribute'.toJS,
      'environment-image'.toJS,
      'neutral'.toJS,
    );
    el.callMethod(
      'setAttribute'.toJS,
      'camera-orbit'.toJS,
      widget.cameraOrbit.toJS,
    );
    el.callMethod(
      'setAttribute'.toJS,
      'camera-target'.toJS,
      widget.cameraTarget.toJS,
    );
    el.callMethod(
      'setAttribute'.toJS,
      'field-of-view'.toJS,
      widget.fieldOfView.toJS,
    );
    if (widget.autoRotate) {
      el.callMethod('setAttribute'.toJS, 'auto-rotate'.toJS, ''.toJS);
    }
    if (widget.animationName != null) {
      el.callMethod(
        'setAttribute'.toJS,
        'animation-name'.toJS,
        widget.animationName!.toJS,
      );
    }

    final style = el.getProperty<JSObject>('style'.toJS);
    style.setProperty('width'.toJS, '100%'.toJS);
    style.setProperty('height'.toJS, '100%'.toJS);
    style.setProperty('backgroundColor'.toJS, 'transparent'.toJS);

    final onLoad = (() {
      if (_disposed || !mounted) return;
      _loaded = true;
      _applyAll(seekSeconds: widget.seekSeconds, applyOrbit: true);
    }).toJS;
    _onLoad = onLoad;
    el.callMethod('addEventListener'.toJS, 'load'.toJS, onLoad);
  }

  /// Applies PBR `muscle_*` base colors and emissive factors via typed JS
  /// interop (parses our own `GlbSceneBridge` output with zero `eval()`).
  void _applyMaterials(JSObject el) {
    final model = el.getProperty<JSObject?>('model'.toJS);
    if (model == null) return;
    final matPattern = RegExp(
      r'getMaterialByName\("([^"]+)"\)'
      r'.*?setBaseColorFactor\(\[([^\]]+)\]\)'
      r'(?:.*?setEmissiveFactor\(\[([^\]]+)\]\))?',
    );
    for (final match in matPattern.allMatches(widget.materialScript)) {
      final name = match.group(1);
      final rgbaRaw = match.group(2);
      if (name == null || rgbaRaw == null) continue;
      final mat = model.callMethod<JSObject?>(
        'getMaterialByName'.toJS,
        name.toJS,
      );
      if (mat == null) continue;
      final pbr = mat.getProperty<JSObject?>('pbrMetallicRoughness'.toJS);
      if (pbr != null) {
        final rgba = rgbaRaw
            .split(',')
            .map((s) => (double.tryParse(s.trim()) ?? 0.0).toJS)
            .toList()
            .toJS;
        pbr.callMethod('setBaseColorFactor'.toJS, rgba);
      }
      final emRaw = match.group(3);
      if (emRaw != null && mat.has('setEmissiveFactor')) {
        final em = emRaw
            .split(',')
            .map((s) => (double.tryParse(s.trim()) ?? 0.0).toJS)
            .toList()
            .toJS;
        mat.callMethod('setEmissiveFactor'.toJS, em);
      }
    }
  }

  void _applyAnimation(JSObject el, {double? seekSeconds}) {
    final animName = widget.animationName;
    if (animName == null || animName.isEmpty) return;
    final available = el.getProperty<JSArray<JSString>?>(
      'availableAnimations'.toJS,
    );
    if (available != null) {
      final names = available.toDart.map((s) => s.toDart).toList();
      if (names.contains(animName)) {
        final current = el.getProperty<JSString?>('animationName'.toJS)?.toDart;
        if (current != animName) {
          el.setProperty('animationName'.toJS, animName.toJS);
        }
      }
    }
    el.setProperty('timeScale'.toJS, widget.timeScale.toJS);
    if (seekSeconds != null) {
      el.setProperty('currentTime'.toJS, seekSeconds.toJS);
    }
    if (widget.isPlaying) {
      el.callMethod('play'.toJS);
    } else {
      el.callMethod('pause'.toJS);
    }
  }

  void _applyCamera(JSObject el, {required bool applyOrbit}) {
    if (applyOrbit) {
      el.setProperty('cameraOrbit'.toJS, widget.cameraOrbit.toJS);
    }
    el.setProperty('fieldOfView'.toJS, widget.fieldOfView.toJS);
    if (widget.autoRotate) {
      el.callMethod('setAttribute'.toJS, 'auto-rotate'.toJS, ''.toJS);
    } else {
      el.callMethod('removeAttribute'.toJS, 'auto-rotate'.toJS);
    }
  }

  void _applyAll({double? seekSeconds, required bool applyOrbit}) {
    final el = _el;
    if (!_loaded || _disposed || el == null) return;
    _applyMaterials(el);
    _applyAnimation(el, seekSeconds: seekSeconds);
    _applyCamera(el, applyOrbit: applyOrbit);
  }

  @override
  void didUpdateWidget(covariant Studio3dGlbViewImpl oldWidget) {
    super.didUpdateWidget(oldWidget);
    final el = _el;
    if (el == null) return;
    if (oldWidget.assetPath != widget.assetPath) {
      _loaded = false;
      el.callMethod(
        'setAttribute'.toJS,
        'src'.toJS,
        'assets/${widget.assetPath}'.toJS,
      );
      return;
    }
    if (!_loaded) return;
    if (oldWidget.materialScript != widget.materialScript) {
      _applyMaterials(el);
    }
    if (oldWidget.animationName != widget.animationName ||
        oldWidget.isPlaying != widget.isPlaying ||
        oldWidget.timeScale != widget.timeScale ||
        oldWidget.seekNonce != widget.seekNonce) {
      _applyAnimation(
        el,
        seekSeconds: oldWidget.seekNonce != widget.seekNonce
            ? widget.seekSeconds
            : null,
      );
    }
    if (oldWidget.fieldOfView != widget.fieldOfView ||
        oldWidget.autoRotate != widget.autoRotate ||
        oldWidget.orbitNonce != widget.orbitNonce) {
      _applyCamera(el, applyOrbit: oldWidget.orbitNonce != widget.orbitNonce);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    final el = _el;
    final onLoad = _onLoad;
    if (el != null && onLoad != null) {
      el.callMethod('removeEventListener'.toJS, 'load'.toJS, onLoad);
    }
    _el = null;
    _onLoad = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView.fromTagName(
      tagName: 'model-viewer',
      onElementCreated: _configureElement,
    );
  }
}
