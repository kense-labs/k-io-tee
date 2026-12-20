namespace io_tee_core;
import std;

fn free_space(cap: i64, used: i64) -> i64 {
    if cap < used || cap < 0 || used < 0 { return -1; }
    return cap - used;
}

fn bytes_equal(a: const u8[:], b: const u8[:]) -> bool {
    if a.len != b.len { return false; }
    for i in a.len {
        if a[i] != b[i] { return false; }
    }
    return true;
}

fn append_copy(dst: u8[>..]&, src: const u8[:]) {
    for i in src.len {
        dst.push(src[i]);
    }
}
