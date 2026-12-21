namespace io_tee;
import std;
import .internal.io_tee_core;

struct TeeState {
    cap_a:        i64     = 64,
    cap_b:        i64     = 64,
    len_a:        i64     = 0,
    len_b:        i64     = 0,
    total_fanned: i64     = 0,
    primary:      u8[256] = [0; 256],
    mirror:       u8[256] = [0; 256],
}

inline fn tee_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid capacity"; }
    return "sink capacity exceeded";
}

inline fn split_stream(t: TeeState&, chunk: const u8[:], written: i64&) -> i64 {
    written = 0;
    let free_a = io_tee_core::free_space(t.cap_a, t.len_a);
    let free_b = io_tee_core::free_space(t.cap_b, t.len_b);
    if free_a < 0 || free_b < 0 || t.cap_a > 256 || t.cap_b > 256 {
        return 1;
    }
    let need = chunk.len;
    if need > free_a || need > free_b {
        return 2;
    }
    let la = t.len_a;
    let lb = t.len_b;
    for i in need {
        let b = chunk[i];
        t.primary[(la + i) & 255] = b;
        t.mirror[(lb + i) & 255] = b;
    }
    t.len_a = la + need;
    t.len_b = lb + need;
    t.total_fanned += need;
    written = need;
    return 0;
}

inline fn sinks_synced(t: TeeState&) -> bool {
    return io_tee_core::bytes_equal(io_tee_core::safe_prefix(t.primary[..], t.len_a), io_tee_core::safe_prefix(t.mirror[..], t.len_b));
}

inline fn drain_both(t: TeeState&, out_a: u8[>..]&, out_b: u8[>..]&) -> i64 {
    let n = t.len_a;
    io_tee_core::append_copy(out_a, io_tee_core::safe_prefix(t.primary[..], t.len_a));
    io_tee_core::append_copy(out_b, io_tee_core::safe_prefix(t.mirror[..], t.len_b));
    t.len_a = 0;
    t.len_b = 0;
    return n;
}
