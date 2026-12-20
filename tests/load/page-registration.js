import http from "k6/http";
import { check, sleep } from "k6";

const adminBase = __ENV.COMPOSER_ADMIN_URL || "http://localhost:9000";

export const options = {
  scenarios: {
    warmup: {
      executor: "constant-vus",
      vus: 5,
      duration: "10s",
      exec: "warmup",
      tags: { phase: "warmup" },
    },
    registration: {
      executor: "constant-vus",
      vus: 5,
      duration: "60s",
      startTime: "10s",
      exec: "registerPages",
      tags: { phase: "measurement" },
    },
  },
  thresholds: {
    "http_req_duration{phase:measurement,kind:valid}": ["p(95)<50"],
    "http_req_duration{phase:measurement,kind:invalid}": ["p(95)<50"],
    "http_reqs{phase:measurement,kind:valid}": ["count>0"],
    "http_reqs{phase:measurement,kind:invalid}": ["count>0"],
    "checks{phase:measurement,kind:valid}": ["rate==1"],
    "checks{phase:measurement,kind:invalid}": ["rate==1"],
  },
};

export function setup() {
  for (let attempt = 0; attempt < 30; attempt++) {
    if (http.get(`${adminBase}/admin/health`, { timeout: "2s" }).status === 200) return;
    sleep(1);
  }
  throw new Error("Composer admin API did not become ready");
}

export function warmup() {
  runCycle("warmup");
}

export function registerPages() {
  runCycle("measurement");
}

function runCycle(phase) {
  const path = `/load-registration-${__VU}`;
  const base = {
    path,
    page_id: `load-registration-${__VU}`,
    type: "rfa",
    rfa: "load-registration-rfa",
    template: "load-registration",
    timeout_ms: 1000,
  };
  const ifa = (actions) => ({ ...base, type: "ifa", interaction: { actions } });
  register(base, 201, phase);
  register(ifa({ add: { publish: "cart.commands" } }), 201, phase);
  register(ifa({ watch: { consume: "stock.updates" } }), 201, phase);
  register(ifa({ add: { publish: "cart.commands", consume: "cart.responses" } }), 201, phase);
  register(ifa({}), 400, phase);
}

function register(page, expected, phase) {
  const tags = { phase, kind: expected === 201 ? "valid" : "invalid" };
  const response = http.post(`${adminBase}/admin/config/pages`, JSON.stringify(page), {
    headers: { "Content-Type": "application/json" },
    responseCallback: http.expectedStatuses(expected),
    tags,
  });
  check(response, {
    [`registration returns ${expected}`]: (result) => result.status === expected,
  }, tags);
}
