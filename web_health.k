namespace web_health;
import std;
import .internal.web_health_core;

struct HealthReport {
    ok:          bool = false,
    rc:          i64  = 0,
    http_status: i64  = 503,
    ready:       bool = false,
    degraded:    bool = false,
    checked:     i64  = 0,
}

inline fn health_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_budget_or_empty_probes"; }
    if rc == 2 { return "malformed_probe_descriptor"; }
    return "unknown_health_error";
}

// Descriptor: comma-separated "C:1:12,O:0:5"
inline fn readiness(probes: const u8[:], max_latency_ms: i64, draining: bool) -> HealthReport {
    if probes.len == 0 || max_latency_ms <= 0 {
        return HealthReport { ok: false, rc: 1, http_status: 503, .. };
    }
    var crit_down: i64 = 0;
    var opt_down:  i64 = 0;
    var checked:   i64 = 0;
    var start:     i64 = 0;
    for i in 0..probes.len + 1 {
        if i == probes.len || probes[i] == 44 {
            var is_crit = false;
            var is_up = false;
            var ms: i64 = 0;
            if !web_health_core::parse_probe(web_health_core::_k_sub(probes[..], start, i), is_crit, is_up, ms) {
                return HealthReport { ok: false, rc: 2, http_status: 503, .. };
            }
            let healthy = is_up && ms <= max_latency_ms;
            if !healthy {
                if is_crit { crit_down += 1; } else { opt_down += 1; }
            }
            checked += 1;
            start = i + 1;
        }
    }
    let not_ready = crit_down > 0 || draining;
    let ready = !not_ready;
    return HealthReport {
        ok:          true,
        rc:          0,
        http_status: if ready { 200 } else { 503 },
        ready:       ready,
        degraded:    opt_down > 0,
        checked:     checked,
    };
}
