// FreeVoid: C++26 library bits that GCC 15 has and Void's GCC 14 lacks.
// Force-included into every C++ translation unit (-include).
#pragma once
#ifdef __cplusplus
#include <string>
#include <string_view>
#if !defined(__cpp_lib_string_view) || __cpp_lib_string_view < 202403L
namespace std {
// P2591: concatenation of strings and string views
inline string operator+(const string& a, string_view b) { string r; r.reserve(a.size() + b.size()); r.append(a); r.append(b); return r; }
inline string operator+(string&& a, string_view b) { a.append(b); return std::move(a); }
inline string operator+(string_view a, const string& b) { string r; r.reserve(a.size() + b.size()); r.append(a); r.append(b); return r; }
inline string operator+(string_view a, string&& b) { b.insert(0, a); return std::move(b); }
}
#endif
#include <version>
#if __cplusplus >= 202002L && defined(__cpp_lib_format) && !defined(__cpp_lib_format_ranges)
#include <format>
#include <vector>
namespace std {
// minimal range formatting for vectors (std::format("{}", vec)), as in C++23 / GCC 15
template <class T, class A>
struct formatter<vector<T, A>, char> {
    constexpr auto parse(format_parse_context& ctx) { return ctx.begin(); }
    template <class Ctx>
    auto format(const vector<T, A>& v, Ctx& ctx) const {
        auto out = ctx.out();
        *out++ = '[';
        bool first = true;
        for (const auto& e : v) {
            if (!first) { *out++ = ','; *out++ = ' '; }
            first = false;
            if constexpr (is_convertible_v<const T&, string_view>) out = std::format_to(out, "\"{}\"", string_view(e));
            else out = std::format_to(out, "{}", e);
        }
        *out++ = ']';
        return out;
    }
};
}
#endif
#endif
