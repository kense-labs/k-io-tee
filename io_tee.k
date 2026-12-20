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

fn tee_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid capacity"; }
    return "sink capacity exceeded";
}

fn split_stream(t: TeeState&, chunk: const u8[:], written: i64&) -> i64 {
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
    for i in need {
        t.primary[t.len_a + i] = chunk[i];
        t.mirror[t.len_b + i] = chunk[i];
    }
    t.len_a += need;
    t.len_b += need;
    t.total_fanned += need;
    written = need;
    return 0;
}

fn sinks_synced(t: TeeState&) -> bool {
    return io_tee_core::bytes_equal(t.primary[0..t.len_a], t.mirror[0..t.len_b]);
}

fn drain_both(t: TeeState&, out_a: u8[>..]&, out_b: u8[>..]&) -> i64 {
    let n = t.len_a;
    io_tee_core::append_copy(out_a, t.primary[0..t.len_a]);
    io_tee_core::append_copy(out_b, t.mirror[0..t.len_b]);
    t.len_a = 0;
    t.len_b = 0;
    return n;
}
