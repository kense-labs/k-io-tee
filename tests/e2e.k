import std;
import io_tee from "..";

fn main() {
    // 01: valid multi-chunk fan-out
    var tee = io_tee::TeeState { cap_a: 8, cap_b: 6, .. };
    var w: i64 = 0;
    assert(io_tee::split_stream(tee, "ab", w) == 0 && w == 2);
    assert(io_tee::split_stream(tee, "cdef", w) == 0 && w == 4);
    assert(io_tee::sinks_synced(tee) && tee.total_fanned == 6);

    // 02: capacity exceeded leaves both sinks unchanged
    let rc_fail = io_tee::split_stream(tee, "x", w);
    assert(rc_fail == 2 && w == 0);
    assert(io_tee::tee_diagnostic(rc_fail) == "sink capacity exceeded");
    assert(tee.len_a == 6 && tee.len_b == 6);

    // 03: drain and isolated replay
    var a: u8[>..] = [];
    var b: u8[>..] = [];
    assert(io_tee::drain_both(tee, a, b) == 6);
    assert(a[..] == "abcdef" && b[..] == "abcdef");
    assert(io_tee::split_stream(tee, "ok", w) == 0 && w == 2);

    // 04: invalid capacity & diagnostics
    var bad_tee = io_tee::TeeState { cap_a: 300, cap_b: 8, .. };
    let rc_inv = io_tee::split_stream(bad_tee, "a", w);
    assert(rc_inv == 1 && w == 0);
    assert(io_tee::tee_diagnostic(0) == "ok");
    assert(io_tee::tee_diagnostic(rc_inv) == "invalid capacity");
    print("E2E OK");
}
