/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_READER_READER_H_
#define QUAIL_READER_READER_H_

#include <cstdint>
#include <vector>

#include "reader/frame.h"
#include "reader/read_options.h"

namespace quail::reader {

/// Validates `frame` and `options`, reads every symbol and writes the
/// serialised results to `out`. Finding nothing is kOk with zero results.
Status Read(const Frame& frame, const ReadOptions& options,
            std::vector<uint8_t>& out);

}

#endif
