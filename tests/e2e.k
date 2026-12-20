import std;
import web_health from "..";

fn main() {
    // 01: ready with optional degraded -> 200; critical down -> 503
    let r1 = web_health::readiness("C:1:10,O:0:5", 100, false);
    assert(r1.ok && r1.ready && r1.degraded && r1.http_status == 200 && r1.checked == 2);
    let r2 = web_health::readiness("C:1:10,C:0:5", 100, false);
    assert(r2.ok && !r2.ready && r2.http_status == 503);
    let r3 = web_health::readiness("C:1:10", 100, true);
    assert(r3.ok && !r3.ready && r3.http_status == 503);

    // 02: diagnostics for invalid budget and malformed probe
    let e1 = web_health::readiness("", 100, false);
    assert(!e1.ok && e1.rc == 1 && web_health::health_diagnostic(e1.rc) == "invalid_budget_or_empty_probes");
    let e2 = web_health::readiness("X:1:10", 100, false);
    assert(!e2.ok && e2.rc == 2 && web_health::health_diagnostic(e2.rc) == "malformed_probe_descriptor");

    // 03: latency budget breach marks critical unhealthy
    let r4 = web_health::readiness("C:1:101", 100, false);
    assert(r4.ok && !r4.ready && r4.http_status == 503);
    // diagnostic coverage
    assert(web_health::health_diagnostic(0) == "ok");
    assert(web_health::health_diagnostic(1) == "invalid_budget_or_empty_probes");
    assert(web_health::health_diagnostic(2) == "malformed_probe_descriptor");
    assert(web_health::health_diagnostic(99) == "unknown_health_error");
    assert(web_health::health_diagnostic(-1) == "unknown_health_error");
    // edge coverage
    let e3 = web_health::readiness("C:2:10", 100, false);
    assert(!e3.ok && e3.rc == 2);
    print("E2E OK");
}
