/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/rs_decoder.h"

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <span>
#include <utility>
#include <vector>

namespace quail::reader {
namespace {

using Poly = std::vector<uint8_t>;

struct Field {
  std::array<uint8_t, 512> exp{};
  std::array<int, 256> log{};
};

Field MakeField() {
  Field f;
  uint32_t x = 1;
  for (std::size_t i = 0; i < 255; ++i) {
    f.exp.at(i) = static_cast<uint8_t>(x);
    f.log.at(x) = static_cast<int>(i);
    x <<= 1U;
    if ((x & 0x100U) != 0) {
      x ^= 0x11DU;
    }
  }
  for (std::size_t i = 255; i < 512; ++i) {
    f.exp.at(i) = f.exp.at(i - 255);
  }
  return f;
}

const Field& F() {
  static const Field field = MakeField();
  return field;
}

uint8_t Mul(uint8_t a, uint8_t b) {
  if (a == 0 || b == 0) {
    return 0;
  }
  const auto& f = F();
  return f.exp.at(static_cast<std::size_t>(f.log.at(a)) +
                  static_cast<std::size_t>(f.log.at(b)));
}

uint8_t Inv(uint8_t a) {
  const auto& f = F();
  return f.exp.at(static_cast<std::size_t>(255 - f.log.at(a)));
}

uint8_t Pow(int e) {
  return F().exp.at(static_cast<std::size_t>(((e % 255) + 255) % 255));
}

uint8_t Eval(const Poly& p, uint8_t x) {
  uint8_t y = 0;
  for (std::size_t i = p.size(); i-- > 0;) {
    y = static_cast<uint8_t>(Mul(y, x) ^ p[i]);
  }
  return y;
}

Poly MulPoly(const Poly& a, const Poly& b) {
  Poly out(a.size() + b.size() - 1, 0);
  for (std::size_t i = 0; i < a.size(); ++i) {
    for (std::size_t j = 0; j < b.size(); ++j) {
      out[i + j] = static_cast<uint8_t>(out[i + j] ^ Mul(a[i], b[j]));
    }
  }
  return out;
}

Poly AddScaledShift(const Poly& a, uint8_t s, const Poly& b) {
  Poly out = a;
  if (out.size() < b.size() + 1) {
    out.resize(b.size() + 1, 0);
  }
  for (std::size_t i = 0; i < b.size(); ++i) {
    out[i + 1] = static_cast<uint8_t>(out[i + 1] ^ Mul(s, b[i]));
  }
  return out;
}

bool Syndromes(std::span<const uint8_t> block, int ecc, Poly& syndromes) {
  syndromes.assign(static_cast<std::size_t>(ecc), 0);
  bool clean = true;
  for (int j = 0; j < ecc; ++j) {
    uint8_t s = 0;
    for (const uint8_t c : block) {
      s = static_cast<uint8_t>(Mul(s, Pow(j)) ^ c);
    }
    syndromes[static_cast<std::size_t>(j)] = s;
    clean = clean && s == 0;
  }
  return clean;
}

uint8_t Discrepancy(const Poly& locator, const Poly& syndromes, int r) {
  uint8_t delta = 0;
  for (std::size_t j = 0; j < locator.size() && std::cmp_less_equal(j, r);
       ++j) {
    delta = static_cast<uint8_t>(
        delta ^ Mul(locator[j], syndromes[static_cast<std::size_t>(r) - j]));
  }
  return delta;
}

Poly Locator(const Poly& syndromes, std::span<const int> erasures, int n,
             int ecc) {
  const auto rho = static_cast<int>(erasures.size());
  Poly locator = {1};
  for (const int pos : erasures) {
    locator = MulPoly(locator, {1, Pow(n - 1 - pos)});
  }
  Poly previous = locator;
  int length = rho;
  for (int r = rho; r < ecc; ++r) {
    const uint8_t delta = Discrepancy(locator, syndromes, r);
    if (delta == 0) {
      previous.insert(previous.begin(), 0);
      continue;
    }
    const Poly next = AddScaledShift(locator, delta, previous);
    if (2 * length <= r + rho) {
      previous.clear();
      for (const uint8_t c : locator) {
        previous.push_back(Mul(c, Inv(delta)));
      }
      length = r + 1 + rho - length;
      locator = next;
      continue;
    }
    previous.insert(previous.begin(), 0);
    locator = next;
  }
  while (locator.size() > 1 && locator.back() == 0) {
    locator.pop_back();
  }
  return locator;
}

int Repair(std::span<uint8_t> block, const Poly& locator, const Poly& syndromes,
           int ecc) {
  const int n = static_cast<int>(block.size());
  Poly omega = MulPoly(syndromes, locator);
  omega.resize(static_cast<std::size_t>(ecc));
  Poly derivative;
  for (std::size_t i = 1; i < locator.size(); ++i) {
    derivative.push_back(i % 2 == 1 ? locator[i] : 0);
  }
  int found = 0;
  for (int i = 0; i < n; ++i) {
    const uint8_t xinv = Pow(-(n - 1 - i));
    if (Eval(locator, xinv) != 0) {
      continue;
    }
    const uint8_t denominator = Eval(derivative, xinv);
    if (denominator == 0) {
      return -1;
    }
    const uint8_t magnitude =
        Mul(Pow(n - 1 - i), Mul(Eval(omega, xinv), Inv(denominator)));
    block[static_cast<std::size_t>(i)] =
        static_cast<uint8_t>(block[static_cast<std::size_t>(i)] ^ magnitude);
    ++found;
  }
  return found;
}

}

int RsCorrect(std::span<uint8_t> block, int ecc,
              std::span<const int> erasures) {
  const int n = static_cast<int>(block.size());
  const auto rho = static_cast<int>(erasures.size());
  if (ecc <= 0 || ecc >= n || rho > ecc ||
      std::ranges::any_of(erasures, [n](int p) { return p < 0 || p >= n; })) {
    return -1;
  }
  Poly syndromes;
  if (Syndromes(block, ecc, syndromes)) {
    return 0;
  }
  const Poly locator = Locator(syndromes, erasures, n, ecc);
  const auto degree = static_cast<int>(locator.size()) - 1;
  if ((2 * (degree - rho)) + rho > ecc) {
    return -1;
  }
  const int found = Repair(block, locator, syndromes, ecc);
  if (found != degree) {
    return -1;
  }
  Poly check;
  return Syndromes(block, ecc, check) ? found : -1;
}

}
