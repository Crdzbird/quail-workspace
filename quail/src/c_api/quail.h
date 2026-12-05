/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_C_API_QUAIL_H_
#define QUAIL_C_API_QUAIL_H_

#include <stdint.h>

#ifdef _WIN32
#define QR_API __declspec(dllexport)
#else
#define QR_API __attribute__((visibility("default")))
#endif

#ifdef __cplusplus
extern "C" {
#endif

/// Major and minor version of the C ABI. qr_abi_version() packs them as
/// (major << 16) | minor. The Dart side refuses a different major version.
enum qr_abi_version_parts { QR_ABI_MAJOR = 0, QR_ABI_MINOR = 15 };

/// Status codes returned by every fallible function.
enum qr_status_code {
  QR_OK = 0,
  QR_ERR_INVALID_ARGUMENT = 1,
  QR_ERR_BUFFER_TOO_SMALL = 2,
  QR_ERR_NOT_FOUND = 3,
  QR_ERR_INTERNAL = 4,
  QR_ERR_UNSUPPORTED = 5,
  QR_ERR_CAPACITY_EXCEEDED = 6,
  QR_ERR_INVALID_UTF8 = 7,
  QR_ERR_EMPTY_PAYLOAD = 8,
  QR_ERR_OUT_OF_MEMORY = 9,
  QR_ERR_FORMAT_NOT_COMPILED = 10,
};

/// Returns a static, NUL-terminated English description of a status code.
/// Never returns NULL; unknown codes get "unknown status".
QR_API const char* qr_status_message(int32_t status);

/// An immutable byte buffer owned by the library (path IR, SVG, PDF, raster
/// or roles). Free it with qr_buffer_free. Thread-safe to read.
typedef struct qr_buffer qr_buffer;

/// Start of the buffer's bytes, valid until qr_buffer_free. NULL for NULL.
QR_API const uint8_t* qr_buffer_data(const qr_buffer* buffer);

/// Size of the buffer in bytes; 0 for NULL.
QR_API int64_t qr_buffer_size(const qr_buffer* buffer);

/// Frees a buffer. NULL is ignored. Freeing twice is undefined.
QR_API void qr_buffer_free(qr_buffer* buffer);

/// Style of data, timing and decoration modules (ADR 0006 units: 1024 per
/// module).
typedef struct qr_module_style {
  /// 0 square, 1 rounded, 2 circle, 3 diamond, 4 connected, 5 liquid,
  /// and since ABI 0.10 (ADR 0025): 6 horizontal bars, 7 vertical bars,
  /// 8 diagonal chain, 9 chain with row and column links too.
  int32_t shape;
  /// Shape size in units, 1 to 1024.
  int32_t scale;
  /// Corner radius in units, 0 to 512.
  int32_t radius;
} qr_module_style;

/// Style of a finder or alignment frame or ball.
typedef struct qr_eye_style {
  /// 0 square, 1 rounded, 2 circle, 3 diamond (balls only), 4 as data,
  /// 5 squircle, 6 flower (balls only), 7 petals (balls only), 8 dotted
  /// (frames only); 5 to 8 since ABI 0.15 (ADR 0030).
  int32_t shape;
  /// Corner radii in units for shape 1: top left, top right, bottom right,
  /// bottom left, each 0 to 3584, given for the top-left finder.
  int32_t radii[4];
  /// 1 to mirror the radii for the other finders.
  int32_t mirror;
} qr_eye_style;

/// Geometry options. Set struct_size to sizeof(qr_geometry_options).
typedef struct qr_geometry_options {
  /// Size of this struct in bytes, for versioning.
  uint32_t struct_size;
  /// Quiet zone in modules, 0 to 64.
  int32_t quiet_zone;
  /// Data module style (also used for decoration).
  qr_module_style data;
  /// 1 to draw timing modules with the data style in the data layer.
  int32_t timing_as_data;
  /// Timing module style when timing_as_data is 0.
  qr_module_style timing;
  /// Finder frame style.
  qr_eye_style finder_frame;
  /// Finder ball style.
  qr_eye_style finder_ball;
  /// Alignment frame style.
  qr_eye_style alignment_frame;
  /// Alignment ball style.
  qr_eye_style alignment_ball;
  /// Outline (ADR 0021): 0 square, 1 circle, 2 rounded square, 3 squircle,
  /// 4 polygon from silhouette_points. Every outline but 0 adds decoration
  /// modules outside the quiet zone up to the outline.
  int32_t silhouette;
  /// Seed mixed into the decoration pattern.
  uint32_t decoration_seed;
  /// Data modules to leave out (logo excavation), one byte per module,
  /// non-zero to hide; NULL with hidden_length 0 for none.
  const uint8_t* hidden;
  /// Bytes in hidden: 0 or size * size.
  int32_t hidden_length;
  /// Rounded square: corner radius in thousandths of half the side, 0 to
  /// 1000. Squircle: exponent 4, 6 or 8. Otherwise 0.
  int32_t silhouette_param;
  /// Polygon outline: x, y pairs in the unit square, 0 to 65536 each;
  /// NULL for other outlines.
  const int32_t* silhouette_points;
  /// Vertices in silhouette_points: 3 to 512 for a polygon, else 0.
  int32_t silhouette_point_count;
  /// 0: the outline contains the symbol and one module of quiet zone and
  /// may cut through the rest of its corners; 1: the whole quiet zone;
  /// 2 (ABI 0.9, ADR 0024): seamless, the outline hugs the bare symbol and
  /// decoration runs up to it, leaving only the outer sides of the finder
  /// patterns light; quiet_zone is then ignored.
  int32_t silhouette_fit;
  /// Empty modules between the outline and the edge, 0 to 16.
  int32_t outer_padding;
  /// Where the symbol sits inside the outline (ABI 0.10, ADR 0025): 0 in
  /// the centre, 1 in the largest square the outline holds, so any figure
  /// can carry a code. Zero-initialised callers keep the centre.
  int32_t silhouette_placement;
  /// What fills the outline around the symbol (ABI 0.11, ADR 0026): 0
  /// decoration modules, 1 rings of dashes one module apart, kept one
  /// module clear of the symbol and clipped to the outline (path IR layer
  /// 8). Ignored for outline 0.
  int32_t decoration_pattern;
  /// With rings: full rings beyond the corners of the symbol and its
  /// one-module margin, 0 to 32; the outline grows to hold them.
  int32_t ring_band;
  /// Palette slots (ABI 0.12, ADR 0025): 0 off, or 1 to 16. Each data and
  /// decoration subpath gets a slot in its path IR group id, picked by a
  /// hash of palette_seed and its first point; those layers set path IR
  /// layer flag bit 1.
  int32_t palette_size;
  /// Seed of the slot choice.
  uint32_t palette_seed;
  /// Pattern over the modules (ABI 0.14, ADR 0029): 0 none, 1 spiral,
  /// 2 concentric, 3 wave lines, 4 rosette, 5 mandala, 6 op art,
  /// 7 halftone dots. Each line becomes a ribbon whose width follows the
  /// module under it; data and decoration layers then fill non-zero.
  int32_t pattern_style;
  /// Distance between lines or dots in units, 256 to 1024 (ignored for 0).
  int32_t pattern_pitch;
  /// Ribbon width over light and over dark modules, in thousandths of
  /// the line spacing, 0 to 1200; 1000 or more fills dark modules.
  int32_t pattern_light;
  int32_t pattern_dark;
  /// 1: the pattern also runs over finder and alignment patterns, whose
  /// eye shapes stay on top; 0: it skips them.
  int32_t pattern_finders;
} qr_geometry_options;

/// Builds the path IR (ADR 0006) of a symbol given as `version` (1 to 40)
/// and `modules`, one byte per module (non-zero dark), row-major, exactly
/// size * size bytes. On QR_OK stores a new buffer in *out_ir.
QR_API int32_t qr_geometry_build(int32_t version, const uint8_t* modules,
                                 int32_t modules_length,
                                 const qr_geometry_options* options,
                                 qr_buffer** out_ir);

/// A logo for qr_logo_solve, in units of 1/1024 module relative to the
/// top-left corner of module (0, 0). Set struct_size to
/// sizeof(qr_logo_options).
typedef struct qr_logo_options {
  /// Size of this struct in bytes, for versioning.
  uint32_t struct_size;
  /// Centre of the logo.
  int32_t center_x;
  /// Centre of the logo.
  int32_t center_y;
  /// Logo width.
  int32_t width;
  /// Logo height.
  int32_t height;
  /// 0 rectangle, 1 rounded rectangle, 2 circle (diameter min(w, h)).
  int32_t shape;
  /// Corner radius for shape 1.
  int32_t corner_radius;
  /// Padding ring added around the logo before excavating.
  int32_t padding;
  /// Share of each block's correction capacity the logo may use:
  /// numerator / denominator, 0 <= numerator <= denominator.
  int32_t budget_numerator;
  /// See budget_numerator.
  int32_t budget_denominator;
  /// 1 to keep alignment patterns under the logo (drawn above it, artwork
  /// clipped out of their 5x5 area); 0 to refuse any overlap.
  int32_t keep_alignment;
} qr_logo_options;

/// The answer of qr_logo_solve (ADR 0015).
typedef struct qr_logo_result {
  /// Size of this struct in bytes, for versioning.
  uint32_t struct_size;
  /// 0 fits, 1 touches function patterns or the quiet zone, 2 exceeds the
  /// error correction budget.
  int32_t verdict;
  /// Most codewords touched in one block.
  int32_t worst_affected;
  /// Codewords allowed per block.
  int32_t allowed;
  /// Largest width that fits with the same shape, aspect and centre.
  int32_t max_width;
  /// Height matching max_width.
  int32_t max_height;
  /// Alignment pattern modules under the logo that were kept.
  int32_t kept_alignment;
} qr_logo_result;

/// Checks a logo against the Reed-Solomon budget of a symbol of `version`
/// (1 to 40) and `ecc` (0 L to 3 H). Fills *result; when verdict is 0
/// stores the excavation mask (one byte per module) in *out_hidden,
/// otherwise sets it to NULL.
QR_API int32_t qr_logo_solve(int32_t version, int32_t ecc,
                             const qr_logo_options* options,
                             qr_logo_result* result, qr_buffer** out_hidden);

/// One check of the scannability analyzer (ADR 0022). `margin` runs from 0
/// (at or past `fail`) through 500 (at `warn`) to 1000 (at `ideal`); a check
/// is lower-is-better when `ideal` is below `fail`.
typedef struct qr_check {
  /// The measured value.
  int32_t value;
  /// Where the check is ideal.
  int32_t ideal;
  /// Where it starts to warn.
  int32_t warn;
  /// Where it fails.
  int32_t fail;
  /// The margin, 0 to 1000.
  int32_t margin;
} qr_check;

/// Number of analyzer checks: 0 codewords, 1 finders, 2 timing,
/// 3 alignment, 4 format, 5 quiet zone, 6 ink.
enum qr_check_count { QR_CHECK_COUNT = 7 };

/// The analyzer's result. Set struct_size to sizeof(qr_analysis).
typedef struct qr_analysis {
  /// Size of this struct in bytes, for versioning.
  uint32_t struct_size;
  /// 0 to 100: a tenth of the smallest margin, at least 1 unless a check
  /// fails.
  int32_t score;
  /// 0 ok, 1 risky, 2 failing.
  int32_t verdict;
  /// Risk flags: bit 0 quiet zone under four modules, bit 1 hidden
  /// modules, bit 2 silhouette outline.
  uint32_t flags;
  /// Data modules whose centre reads the wrong colour.
  int32_t wrong_modules;
  /// Data modules hidden by the excavation mask.
  int32_t hidden_modules;
  /// The checks, indexed as qr_check_count lists them.
  qr_check checks[QR_CHECK_COUNT];
} qr_analysis;

/// Analyzes the path IR in `ir`, built from the `modules` (one byte per
/// module) of a symbol of `version` (1 to 40) and `ecc` (0 L to 3 H) with
/// the excavation `hidden` (one byte per module, or NULL).
QR_API int32_t qr_analyze(int32_t version, int32_t ecc, const uint8_t* modules,
                          const uint8_t* hidden, const uint8_t* ir,
                          int64_t ir_length, qr_analysis* out);

/// What qr_envelope_check checks besides the style. Set struct_size to
/// sizeof(qr_envelope_input). Zero for contrast_milli or
/// module_pixels_milli means not known; that bound is then skipped.
typedef struct qr_envelope_input {
  /// Size of this struct in bytes, for versioning.
  uint32_t struct_size;
  /// 0 no logo, 1 a logo the solver accepts with a budget of at most one
  /// half, 2 any other logo.
  int32_t logo;
  /// Worst WCAG contrast ratio times 1000.
  int32_t contrast_milli;
  /// Drawn device pixels per module times 1000.
  int32_t module_pixels_milli;
  /// 1 when light modules are drawn on a dark background.
  int32_t inverted;
  /// 1 when a brush's contrast cannot be measured, such as a shader.
  int32_t unmeasured;
} qr_envelope_input;

/// Checks a style against the safe envelope (ADR 0022). Stores the
/// violations in *out_violations, 0 when inside: bit 0 data shape, 1
/// timing shape, 2 finder shape, 3 alignment shape, 4 quiet zone, 5 logo,
/// 6 contrast, 7 module pixels, 8 inverted, 9 unmeasured brush.
QR_API int32_t qr_envelope_check(const qr_geometry_options* options,
                                 const qr_envelope_input* input,
                                 uint32_t* out_violations);

/// An 8-bit sRGB colour with alpha.
typedef struct qr_rgba {
  /// Red.
  uint8_t r;
  /// Green.
  uint8_t g;
  /// Blue.
  uint8_t b;
  /// Alpha; 0 is transparent.
  uint8_t a;
} qr_rgba;

/// Export options. Set struct_size to sizeof(qr_export_options).
typedef struct qr_export_options {
  /// Size of this struct in bytes, for versioning.
  uint32_t struct_size;
  /// Fill per filled path IR layer role (0 to 6); index 7 (the outline)
  /// is never filled as code.
  qr_rgba fills[8];
  /// Background; alpha 0 means none.
  qr_rgba background;
  /// Background corner radius in units.
  int32_t background_radius;
  /// SVG width attribute in pixels; 0 omits it.
  int32_t width_px;
  /// PDF module size in points, 1 to 72.
  int32_t module_points;
  /// UTF-8 title (may be NULL when title_length is 0).
  const char* title;
  /// Title length in bytes, 0 to 4096.
  int32_t title_length;
  /// UTF-8 description (may be NULL when description_length is 0).
  const char* description;
  /// Description length in bytes, 0 to 4096.
  int32_t description_length;
  /// 0: the background fills the silhouette outline when the IR has one,
  /// else the rectangle (ADR 0021); 1: always the rectangle with
  /// background_radius.
  int32_t background_shape;
  /// Palette colours (ABI 0.12, ADR 0025): layers built with a palette
  /// fill each subpath with entry (group id % palette_length); NULL with
  /// palette_length 0 keeps the per-layer fills.
  const qr_rgba* palette;
  /// Entries in palette, 0 to 16.
  int32_t palette_length;
  /// Linear gradient (ABI 0.13, ADR 0028): layer roles 0 to 6 whose bit
  /// (1 << role) is set are filled with it instead of their fill; palette
  /// layers keep the palette when one is given. The SVG draws the
  /// gradient; the PDF fills those layers with its first colour. Bits 7
  /// and up must be 0.
  uint32_t gradient_roles;
  /// Direction in 1/65536 of a turn: 0 runs left to right, 16384 top to
  /// bottom. The gradient runs across the canvas through its centre, from
  /// the centre minus (width / 2 * cos, height / 2 * sin) to the centre
  /// plus them.
  int32_t gradient_angle;
  /// Gradient colours from start to end (may be NULL when
  /// gradient_length is 0).
  const qr_rgba* gradient_colors;
  /// Offsets of the colours, 0 to 65536 and never decreasing, one per
  /// colour; NULL spaces them evenly.
  const int32_t* gradient_stops;
  /// Colours in the gradient: 0 (none) or 2 to 16.
  int32_t gradient_length;
} qr_export_options;

/// Writes the path IR in `ir` as an SVG document into *out_svg.
QR_API int32_t qr_export_svg(const uint8_t* ir, int64_t ir_length,
                             const qr_export_options* options,
                             qr_buffer** out_svg);

/// Writes the path IR in `ir` as a one-page PDF into *out_pdf.
QR_API int32_t qr_export_pdf(const uint8_t* ir, int64_t ir_length,
                             const qr_export_options* options,
                             qr_buffer** out_pdf);

/// Rasterizes the path IR in `ir` at `pixels_per_module` (1 to 64) into an
/// 8-bit grayscale buffer (255 light) of *out_width by *out_height pixels.
QR_API int32_t qr_rasterize(const uint8_t* ir, int64_t ir_length,
                            int32_t pixels_per_module, int32_t* out_width,
                            int32_t* out_height, qr_buffer** out_gray);

/// Module roles of a symbol of `version` (1 to 40), 4 bytes per module,
/// row-major: role (0 data, 1 finder frame, 2 finder ball, 3 separator,
/// 4 timing, 5 alignment frame, 6 alignment ball, 7 format, 8 version,
/// 9 dark module), group, bit, and 1 when the module carries a codeword.
/// A second section follows with one little-endian int16 codeword index per
/// module (-1 for none).
QR_API int32_t qr_roles(int32_t version, qr_buffer** out_roles);

/// Options for qr_encode. Set struct_size to sizeof(qr_encode_options).
typedef struct qr_encode_options {
  /// Size of this struct in bytes, for versioning.
  uint32_t struct_size;
  /// Error correction level: 0 L, 1 M, 2 Q, 3 H.
  int32_t ecc;
  /// Smallest version to consider, 1 to 40.
  int32_t min_version;
  /// Largest version to consider, 1 to 40.
  int32_t max_version;
  /// Forced mask 0 to 7, or -1 to choose by penalty.
  int32_t mask;
  /// 1 to raise the level while the chosen version still fits.
  int32_t boost_ecc;
  /// ECI 26 header for text: 0 when non-ASCII, 1 always, 2 never.
  int32_t eci;
  /// 1 to encode data as one byte segment without ECI, 0 for UTF-8 text.
  int32_t binary;
} qr_encode_options;

/// Facts about an encoded symbol or a failed encode.
/// Set struct_size to sizeof(qr_encode_info).
typedef struct qr_encode_info {
  /// Size of this struct in bytes, for versioning.
  uint32_t struct_size;
  /// Version 1 to 40, on success.
  int32_t version;
  /// Level used after any boost, 0 L to 3 H, on success.
  int32_t ecc;
  /// Mask pattern 0 to 7, on success.
  int32_t mask;
  /// Side length in modules; also set on QR_ERR_BUFFER_TOO_SMALL.
  int32_t size;
  /// Bits the payload needs at max_version, on QR_ERR_CAPACITY_EXCEEDED.
  int32_t required_bits;
  /// Data bits available at max_version, on QR_ERR_CAPACITY_EXCEEDED.
  int32_t capacity_bits;
} qr_encode_info;

/// Returns the packed ABI version of the loaded library. Never fails.
QR_API uint32_t qr_abi_version(void);

/// Returns 1 when the library was built with the reader, 0 otherwise.
QR_API int32_t qr_has_reader(void);

/// M0 spike. Decodes the first QR code in an 8-bit grayscale image.
/// pixels must hold row_stride * height bytes and row_stride >= width.
/// On QR_OK, writes up to text_capacity bytes of UTF-8 text (no terminator)
/// to text and the full text length to text_length. Returns
/// QR_ERR_BUFFER_TOO_SMALL with text_length set when text_capacity is short.
/// The caller owns every buffer. Thread-safe.
QR_API int32_t qr_spike_decode_gray8(const uint8_t* pixels, int32_t width,
                                     int32_t height, int32_t row_stride,
                                     uint8_t* text, int32_t text_capacity,
                                     int32_t* text_length);

/// Encodes length bytes of data (UTF-8 text unless options->binary is 1)
/// into modules, one byte per module (1 dark, 0 light), row-major, size *
/// size bytes. Fills info on success and on the errors noted in its fields.
/// The caller owns every buffer; modules_capacity of 31329 (177 * 177) is
/// always enough. Deterministic and thread-safe.
QR_API int32_t qr_encode(const uint8_t* data, int32_t length,
                         const qr_encode_options* options, uint8_t* modules,
                         int32_t modules_capacity, qr_encode_info* info);

/// A caller-owned image to read (ADR 0008). Set struct_size to
/// sizeof(qr_frame). The reader crops to the crop rectangle (all zero means
/// the whole frame), then rotates clockwise by rotation degrees.
typedef struct qr_frame {
  /// Size of this struct in bytes, for versioning.
  uint32_t struct_size;
  /// First byte of the first row.
  const uint8_t* pixels;
  /// Bytes readable at pixels; at least row_stride * (height - 1) plus one
  /// row.
  int64_t length;
  /// Width and height in pixels, 1 to 8192 each, at most 33554432 pixels.
  int32_t width;
  int32_t height;
  /// Bytes from one row to the next, at least width times bytes per pixel.
  int32_t row_stride;
  /// 0 gray8 (also the Y plane of YUV), 1 RGBA8888, 2 BGRA8888.
  int32_t format;
  /// 0, 90, 180 or 270.
  int32_t rotation;
  /// Crop rectangle in pixels; all zero for the whole frame.
  int32_t crop_left;
  int32_t crop_top;
  int32_t crop_width;
  int32_t crop_height;
} qr_frame;

/// Reader options (zxing-cpp v3.1.1 ReaderOptions). Set struct_size to
/// sizeof(qr_read_options).
typedef struct qr_read_options {
  /// Size of this struct in bytes, for versioning.
  uint32_t struct_size;
  /// Format bits: 1 QR, 2 Micro QR, 4 rMQR, 8 linear, 16 Aztec, 32 Data
  /// Matrix, 64 MaxiCode, 128 PDF417. Micro QR and rMQR return
  /// QR_ERR_UNSUPPORTED until phase 2; formats not compiled in return
  /// QR_ERR_FORMAT_NOT_COMPILED.
  int32_t formats;
  /// 1 to enable each zxing-cpp pass, 0 to skip it.
  int32_t try_harder;
  int32_t try_rotate;
  int32_t try_invert;
  int32_t try_downscale;
  /// 1 when the image is a clean, unrotated rendering of one symbol.
  int32_t is_pure;
  /// 1 to also return symbols found but not decoded, with an error type.
  int32_t return_errors;
  /// 0 local average, 1 global histogram, 2 fixed threshold, 3 bool cast.
  int32_t binarizer;
  /// Downscale images whose larger side exceeds this, 0 to 65535.
  int32_t downscale_threshold;
  /// Downscale step, 2 to 8.
  int32_t downscale_factor;
  /// Most symbols to return, 1 to 16.
  int32_t max_symbols;
  /// 1 to run the second chance (ADR 0018) when the primary passes decode
  /// fewer than max_symbols symbols.
  int32_t second_chance;
  /// Optional style hint: one byte per module of the expected symbol, non
  /// zero where the caller knows modules are hidden (a logo); NULL with
  /// length 0 for none. At most 31329 bytes.
  const uint8_t* hint_hidden;
  int64_t hint_hidden_length;
} qr_read_options;

/// Reads every symbol in frame and stores the results in a new buffer at
/// *out (format in docs/c-abi.md); finding nothing is QR_OK with zero
/// results. Returns QR_ERR_INVALID_ARGUMENT for a bad frame or options and
/// QR_ERR_UNSUPPORTED in builds without the reader. Thread-safe.
QR_API int32_t qr_read(const qr_frame* frame, const qr_read_options* options,
                       qr_buffer** out);

/// Frame quality (R18). Set struct_size to sizeof(qr_quality).
typedef struct qr_quality {
  /// Size of this struct in bytes, for versioning.
  uint32_t struct_size;
  /// Mean squared Laplacian of the luminance over the squared contrast;
  /// low values mean blur.
  double sharpness;
  /// 5th to 95th luminance percentile spread, 0 to 255.
  double contrast;
  /// Mean luminance, 0 to 255.
  double brightness;
  /// Share of 16-pixel tiles whose mean is 245 or more, 0 to 1.
  double glare;
} qr_quality;

/// Measures the quality of the cropped and rotated frame. Same frame rules
/// as qr_read; QR_ERR_UNSUPPORTED in builds without the reader.
QR_API int32_t qr_measure(const qr_frame* frame, qr_quality* out);

#ifdef __cplusplus
}
#endif

#endif
