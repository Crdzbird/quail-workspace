import 'package:quail/src/core/core_memory.dart';

/// Every C function of the core, with pointers as integer addresses in
/// [memory] (ADR 0023). `ffi_calls.dart` binds them with `dart:ffi`,
/// `wasm_calls.dart` with the Emscripten module.
abstract interface class CoreCalls {
  /// The memory the core runs in.
  CoreMemory get memory;

  /// `qr_abi_version`.
  int abiVersion();

  /// `qr_has_reader`.
  int hasReader();

  /// `qr_status_message`: address of a static C string.
  int statusMessage(int status);

  /// `qr_buffer_data`.
  int bufferData(int buffer);

  /// `qr_buffer_size`.
  int bufferSize(int buffer);

  /// `qr_buffer_free`.
  void bufferFree(int buffer);

  /// `qr_encode`.
  int encode(int data, int length, int options, int modules, int cap, int info);

  /// `qr_geometry_build`.
  int geometryBuild(int version, int modules, int length, int options, int out);

  /// `qr_roles`.
  int roles(int version, int out);

  /// `qr_logo_solve`.
  int logoSolve(int version, int ecc, int options, int result, int out);

  /// `qr_export_svg`.
  int exportSvg(int ir, int length, int options, int out);

  /// `qr_export_pdf`.
  int exportPdf(int ir, int length, int options, int out);

  /// `qr_rasterize`.
  int rasterize(int ir, int length, int ppm, int width, int height, int out);

  /// `qr_analyze`.
  int analyze(
    int version,
    int ecc,
    int modules,
    int hidden,
    int ir,
    int length,
    int out,
  );

  /// `qr_envelope_check`.
  int envelopeCheck(int options, int input, int out);

  /// `qr_read`.
  int read(int frame, int options, int out);

  /// `qr_measure`.
  int measure(int frame, int out);
}
