import 'dart:ffi';

/// Whether this Mac has OpenGL on its graphics chip, as media_kit_video asks
/// for it to show mpv's picture (`OpenGLHelpers.createPixelFormat`).
///
/// Some Macs have none, a Mac in a virtual machine for one: media_kit_video
/// would then stop the app as the picture appears. The player draws the
/// picture with the processor instead.
bool macOSHasAcceleratedOpenGL() {
  // OpenGL is in the process: media_kit_video and libmpv link it.
  final process = DynamicLibrary.process();
  if (!process.providesSymbol('CGLChoosePixelFormat')) return false;
  final choose = process
      .lookupFunction<_ChoosePixelFormatC, _ChoosePixelFormat>(
        'CGLChoosePixelFormat',
      );
  final destroy = process
      .lookupFunction<_DestroyPixelFormatC, _DestroyPixelFormat>(
        'CGLDestroyPixelFormat',
      );
  final allocate = process.lookupFunction<_MallocC, _Malloc>('malloc');
  final free = process.lookupFunction<_FreeC, _Free>('free');

  final attributes = allocate(_pixelFormat.length * sizeOf<Int32>())
      .cast<Int32>();
  final format = allocate(sizeOf<Pointer<Void>>()).cast<Pointer<Void>>();
  final count = allocate(sizeOf<Int32>()).cast<Int32>();
  try {
    for (var i = 0; i < _pixelFormat.length; i++) {
      attributes[i] = _pixelFormat[i];
    }
    format.value = nullptr;
    final error = choose(attributes, format, count);
    final found = format.value != nullptr;
    if (found) destroy(format.value);
    return error == _noError && found;
  } finally {
    free(attributes.cast());
    free(format.cast());
    free(count.cast());
  }
}

/// The pixel format media_kit_video asks for, from CGLTypes.h of macOS:
/// OpenGL 3.2 core, on the graphics chip, double buffered, 64-bit floating
/// point colors, kept after a swap, offline chips allowed, and following a
/// switch of chip.
const List<int> _pixelFormat = [
  99, // kCGLPFAOpenGLProfile
  0x3200, // kCGLOGLPVersion_3_2_Core
  73, // kCGLPFAAccelerated
  5, // kCGLPFADoubleBuffer
  8, // kCGLPFAColorSize
  64,
  58, // kCGLPFAColorFloat
  76, // kCGLPFABackingStore
  96, // kCGLPFAAllowOfflineRenderers
  101, // kCGLPFASupportsAutomaticGraphicsSwitching
  0,
];

/// kCGLNoError.
const int _noError = 0;

typedef _ChoosePixelFormatC = Int32 Function(
  Pointer<Int32> attributes,
  Pointer<Pointer<Void>> format,
  Pointer<Int32> count,
);
typedef _ChoosePixelFormat = int Function(
  Pointer<Int32> attributes,
  Pointer<Pointer<Void>> format,
  Pointer<Int32> count,
);
typedef _DestroyPixelFormatC = Int32 Function(Pointer<Void> format);
typedef _DestroyPixelFormat = int Function(Pointer<Void> format);
typedef _MallocC = Pointer<Void> Function(IntPtr size);
typedef _Malloc = Pointer<Void> Function(int size);
typedef _FreeC = Void Function(Pointer<Void> pointer);
typedef _Free = void Function(Pointer<Void> pointer);
