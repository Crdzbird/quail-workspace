/* SPDX-License-Identifier: Apache-2.0 */
#include <cstddef>

#ifdef __ANDROID__
/// Stands in for __cxa_demangle on Android (linked with --defsym, ADR 0011):
/// libc++abi's terminate handler only uses it to print a readable type name
/// before aborting, and the demangler costs about 130 KB. Reports that the
/// name cannot be demangled, so the message shows the mangled name.
extern "C" __attribute__((visibility("hidden"))) char* quail_no_demangle(
    [[maybe_unused]] const char* mangled, [[maybe_unused]] const char* buffer,
    [[maybe_unused]] const std::size_t* length, int* status) {
  if (status != nullptr) {
    *status = -2;
  }
  return nullptr;
}
#endif
