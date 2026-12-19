/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_ENCODER_BIT_BUFFER_H_
#define QUAIL_ENCODER_BIT_BUFFER_H_

#include <cstddef>
#include <cstdint>
#include <span>
#include <utility>
#include <vector>

namespace quail::encoder {

/// A growing sequence of bits, packed into bytes, most significant bit
/// first. Unused bits of the last byte are 0.
class BitBuffer {
 public:
  [[nodiscard]] std::size_t size() const { return size_; }

  [[nodiscard]] bool operator[](std::size_t i) const {
    return ((static_cast<unsigned>(bytes_[i / 8]) >> (7U - (i % 8))) & 1U) != 0;
  }

  void Reserve(std::size_t bits) { bytes_.reserve((bits + 7) / 8); }

  /// Appends the low `count` bits of `value` (0 to 32).
  void Append(uint32_t value, int count) {
    for (auto left = static_cast<unsigned>(count); left > 0;) {
      const auto used = static_cast<unsigned>(size_ % 8);
      if (used == 0) {
        bytes_.push_back(0);
      }
      const unsigned take = left < 8 - used ? left : 8 - used;
      const uint32_t part = (value >> (left - take)) & ((1U << take) - 1U);
      bytes_.back() |= static_cast<uint8_t>(part << (8 - used - take));
      size_ += take;
      left -= take;
    }
  }

  /// Appends whole bytes.
  void AppendBytes(std::span<const uint8_t> bytes) {
    if (size_ % 8 == 0) {
      bytes_.insert(bytes_.end(), bytes.begin(), bytes.end());
      size_ += bytes.size() * 8;
      return;
    }
    Reserve(size_ + (bytes.size() * 8));
    for (const uint8_t b : bytes) {
      Append(b, 8);
    }
  }

  /// Appends every bit of `other`.
  void AppendAll(const BitBuffer& other) {
    const std::size_t whole = other.size_ / 8;
    const std::span<const uint8_t> bytes(other.bytes_);
    AppendBytes(bytes.first(whole));
    const auto rest = static_cast<int>(other.size_ % 8);
    if (rest > 0) {
      Append(static_cast<uint32_t>(bytes[whole]) >>
                 (8U - static_cast<unsigned>(rest)),
             rest);
    }
  }

  /// The packed bytes, taken out of the buffer.
  [[nodiscard]] std::vector<uint8_t> Release() && { return std::move(bytes_); }

 private:
  std::vector<uint8_t> bytes_;
  std::size_t size_ = 0;
};

}

#endif
