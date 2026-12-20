import std;
import web_health from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let probes = ["C:1:20,O:1:10", "C:1:20,O:0:10", "C:0:20,O:1:10", "C:1:80", "BAD", ""];
    let buds = [0, 50, 100];
    for pi in 6 {
        for bi in 3 {
            for dr in 2 {
                let drain = dr == 1;
                let r = web_health::readiness(probes[pi], buds[bi], drain);
                let exp = pi < 4 && buds[bi] > 0;
                let crit_bad = (pi == 2) || (pi == 3 && buds[bi] < 80);
                let want_ready = exp && !crit_bad && !drain;
                let post = if exp {
                    r.rc == 0 && r.ready == want_ready && r.http_status == (if want_ready { 200 } else { 503 })
                } else {
                    r.rc != 0 && !r.ready && r.http_status == 503
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
