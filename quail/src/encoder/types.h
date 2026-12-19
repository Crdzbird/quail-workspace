/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_ENCODER_TYPES_H_
#define QUAIL_ENCODER_TYPES_H_

#include <cstdint>
#include <utility>
#include <vector>

#include "bit_buffer.h"

namespace quail::encoder {

enum class EccLevel : uint8_t {
  kLow = 0,
  kMedium = 1,
  kQuartile = 2,
  kHigh = 3,
};

enum class Mode : uint8_t {
  kNumeric = 1,
  kAlphanumeric = 2,
  kByte = 4,
  kEci = 7,
  kKanji = 8,
};

enum class EciPolicy : uint8_t { kAuto = 0, kAlways = 1, kNever = 2 };

enum class ErrorCode : uint8_t {
  kOk = 0,
  kInvalidArgument,
  kInvalidUtf8,
  kInvalidKanji,
  kCapacityExceeded,
  kEmptyPayload,
};

constexpr int kMinVersion = 1;
constexpr int kMaxVersion = 40;
constexpr int kAutoMask = -1;
constexpr int kUtf8Eci = 26;

struct EncodeOptions {
  EccLevel ecc = EccLevel::kMedium;
  int min_version = kMinVersion;
  int max_version = kMaxVersion;
  int mask = kAutoMask;
  bool boost_ecc = true;
  EciPolicy eci = EciPolicy::kAuto;
};

struct Segment {
  Mode mode = Mode::kByte;
  int num_chars = 0;
  BitBuffer bits;
};

struct QrCode {
  int version = 0;
  EccLevel ecc = EccLevel::kMedium;
  int mask = 0;
  int size = 0;
  std::vector<uint8_t> modules;
};

struct EncodeError {
  ErrorCode code = ErrorCode::kOk;
  int required_bits = 0;
  int capacity_bits = 0;
};

template <typename T>
class Result {
 public:
  explicit Result(T value) : value_(std::move(value)) {}
  explicit Result(EncodeError error) : error_(error) {}

  [[nodiscard]] bool ok() const { return error_.code == ErrorCode::kOk; }
  [[nodiscard]] const T& value() const { return value_; }
  [[nodiscard]] T& value() { return value_; }
  [[nodiscard]] const EncodeError& error() const { return error_; }

 private:
  T value_{};
  EncodeError error_{};
};

}

#endif
