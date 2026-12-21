namespace io_tee_core;
import std;

inline fn free_space(cap: i64, used: i64) -> i64 {
    if cap < used || cap < 0 || used < 0 { return -1; }
    return cap - used;
}

inline fn safe_prefix(b: const u8[:], n: i64) -> const u8[:] {
    let hi = if n < 0 { 0 } else if n > b.len { b.len } else { n };
    return b[0..hi];
}

inline fn bytes_equal(a: const u8[:], b: const u8[:]) -> bool {
    if a.len != b.len { return false; }
    for i in a.len {
        if a[i] != b[i] { return false; }
    }
    return true;
}

inline fn append_copy(dst: u8[>..]&, src: const u8[:]) {
    dst.append(src);
}
