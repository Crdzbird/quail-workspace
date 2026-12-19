/* SPDX-License-Identifier: Apache-2.0 */
#include <cstdint>

#include "quail.h"

extern "C" {

uint32_t qr_abi_version(void) {
  return (static_cast<uint32_t>(QR_ABI_MAJOR) << 16U) |
         static_cast<uint32_t>(QR_ABI_MINOR);
}

int32_t qr_has_reader(void) { return QUAIL_WITH_READER ? 1 : 0; }
}
