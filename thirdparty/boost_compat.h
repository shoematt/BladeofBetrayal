// Boost compatibility header for C++14
// Resolves namespace ambiguities in older Boost versions

#ifndef BOOST_COMPAT_H
#define BOOST_COMPAT_H

// Ensure std namespace types are preferred
#include <utility>
#include <vector>
#include <complex>

// Make sure Boost sees the standard library types
using std::pair;
using std::vector;
using std::complex;

#endif // BOOST_COMPAT_H
