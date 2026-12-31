#include <algorithm>
#include <cassert>
#include <cstdint>
#include <iostream>
#include <vector>

namespace {

int32_t compute_reuse_prefix_len(
    const std::vector<int32_t>& cached,
    const std::vector<int32_t>& prompt,
    bool cache_valid,
    int32_t cached_n_ctx,
    int32_t current_n_ctx) {
    if (!cache_valid || cached_n_ctx != current_n_ctx || cached.empty() || prompt.size() <= 1) {
        return 0;
    }
    const size_t max_lcp = std::min(cached.size(), prompt.size());
    size_t lcp = 0;
    while (lcp < max_lcp && cached[lcp] == prompt[lcp]) {
        ++lcp;
    }
    const size_t max_reusable = prompt.size() - 1;
    return static_cast<int32_t>(std::min(lcp, max_reusable));
}

}  // namespace

int main() {
    // 1. Exact match still re-evaluates the final token.
    assert(compute_reuse_prefix_len({1, 2, 3, 4}, {1, 2, 3, 4}, true, 4096, 4096) == 3);

    // 2. Appended turn reuses full previous cache.
    assert(compute_reuse_prefix_len({1, 2, 3}, {1, 2, 3, 4, 5}, true, 4096, 4096) == 3);

    // 3. Diverged suffix stops at first mismatch.
    assert(compute_reuse_prefix_len({1, 2, 9, 4}, {1, 2, 3, 4}, true, 4096, 4096) == 2);

    // 4. Context change invalidates cache completely.
    assert(compute_reuse_prefix_len({1, 2, 3}, {1, 2, 3, 4}, true, 2048, 4096) == 0);

    // 5. Invalid cache flag returns 0.
    assert(compute_reuse_prefix_len({1, 2, 3}, {1, 2, 3, 4}, false, 4096, 4096) == 0);

    // 6. Single-token or empty prompts return 0.
    assert(compute_reuse_prefix_len({1, 2, 3}, {1}, true, 4096, 4096) == 0);
    assert(compute_reuse_prefix_len({1, 2, 3}, {}, true, 4096, 4096) == 0);

    std::cout << "All native host prefix tests passed.\n";
    return 0;
}
