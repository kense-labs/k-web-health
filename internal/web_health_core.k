namespace web_health_core;
import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn parse_u(s: const u8[:], a: i64, b: i64) -> i64 {
    if a >= b { return -1; }
    var v: i64 = 0;
    for i in a..b {
        let c = s[i];
        if c < 48 || c > 57 { return -1; }
        v = v * 10 + (c - 48) as i64;
        if v > 1000000 { return -1; }
    }
    return v;
}

// Parse "kind:up:ms" where kind in {C,O}, up in {0,1}
inline fn parse_probe(seg: const u8[:], is_crit: bool&, is_up: bool&, lat_ms: i64&) -> bool {
    if seg.len < 5 { return false; }
    if seg[1] != 58 || seg[3] != 58 { return false; }
    if seg[0] == 67 { is_crit = true; }
    else if seg[0] == 79 { is_crit = false; }
    else { return false; }
    if seg[2] == 49 { is_up = true; }
    else if seg[2] == 48 { is_up = false; }
    else { return false; }
    let ms = parse_u(seg, 4, seg.len);
    if ms < 0 { return false; }
    lat_ms = ms;
    return true;
}
