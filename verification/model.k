import std;
import io_tee from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    let payload: const u8[:] = "01234567";
    for cap_a in 1..5 {
        for cap_b in 1..5 {
            for pre in 0..3 {
                for add in 0..4 {
                    var t = io_tee::TeeState { cap_a: cap_a, cap_b: cap_b, .. };
                    var w0: i64 = 0;
                    if pre <= cap_a && pre <= cap_b {
                        let _ = io_tee::split_stream(t, payload[0..pre], w0);
                    }
                    let before_a = t.len_a;
                    let before_b = t.len_b;
                    let want = add <= (cap_a - before_a) && add <= (cap_b - before_b);
                    var w: i64 = -1;
                    let rc = io_tee::split_stream(t, payload[0..add], w);
                    var ok = io_tee::sinks_synced(t);
                    if rc == 0 {
                        if w != add || t.len_a != before_a + add || t.len_b != before_b + add { ok = false; }
                    } else {
                        if w != 0 || t.len_a != before_a || t.len_b != before_b { ok = false; }
                    }
                    law(k, want, rc == 0, ok);
                    k += 1;
                }
            }
        }
    }
    for cap in 1..6 {
        var pt = io_tee::TeeState { cap_a: cap, cap_b: 4, .. };
        var pw: i64 = 0;
        let rem0 = io_tee::remaining_capacity(pt);
        let rc = io_tee::split_partial(pt, payload, pw);
        let want_w = if cap < 4 { cap } else { 4 };
        let ok = rc == 0 && rem0 == want_w && pw == want_w
            && io_tee::remaining_capacity(pt) == 0
            && io_tee::peek_primary(pt).len == want_w
            && io_tee::peek_mirror(pt).len == want_w
            && io_tee::sinks_synced(pt);
        io_tee::reset(pt);
        let ok2 = ok && pt.len_a == 0 && pt.len_b == 0 && pt.total_fanned == 0;
        law(k, true, ok2, ok2);
        k += 1;
    }
}
