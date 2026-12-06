// Regenerate the positive certificate with Andrew V. Sutherland's pinned engine.
// Usage: node regenerate.cjs /path/to/g2ratpoints738/closure.js output.json|--audit
"use strict";
const fs = require("node:fs");
const crypto = require("node:crypto");
const vm = require("node:vm");

if (process.argv.length !== 4) {
    throw new Error("Usage: node regenerate.cjs PATH_TO_UPSTREAM_CLOSURE_JS OUTPUT_JSON|--audit");
}
const code = fs.readFileSync(process.argv[2], "utf8").replace(/\r\n/g, "\n");
const sha = crypto.createHash("sha256").update(code).digest("hex");
const expected = "4a0fa2d5301ea3be5cd858ed4cfc113d89374f3445bf9295284dc8b3ec0dfe82";
if (sha !== expected) throw new Error("Unexpected upstream closure.js digest: " + sha);
const context = vm.createContext({});
vm.runInContext(code, context);
const curve = "743425 -16144220 60026500 172162750 40133975 -46160230 6838225";
const engine = context.Closure;
const seeds = ["0", "-2/5", "-1/5", "5/2"];
function run(quartet, restrict) {
    const state = engine.start(curve, quartet.join(" "), {K: restrict});
    while (!state.step(1000)) {}
    return state;
}
function audit() {
    const xs = ["-5/3", "-3/2", "-3/4", "-1/2", "-2/5", "-1/5", "0", "1/4", "1/3", "1/2", "4/3", "5/2"];
    const histogram = {};
    for (let a=0; a<xs.length; ++a) {
        for (let b=a+1; b<xs.length; ++b) {
            for (let c=b+1; c<xs.length; ++c) {
                for (let d=c+1; d<xs.length; ++d) {
                    const quartet=[xs[a],xs[b],xs[c],xs[d]];
                    if (quartet.every(x=>seeds.includes(x))) continue;
                    const size=engine.result(run(quartet,0)).xs.length;
                    histogram[size]=(histogram[size]||0)+1;
                }
            }
        }
    }
    const expectedCounts={"4":440,"6":49,"8":4,"10":1};
    if (JSON.stringify(histogram)!==JSON.stringify(expectedCounts)) {
        throw new Error("Unexpected terminal closure counts: "+JSON.stringify(histogram));
    }
    console.log("Unrestricted upstream terminal closure counts: "+JSON.stringify(histogram));
}
if (process.argv[3] === "--audit") {
    audit();
} else {
    const state = run(seeds,16);
    const result = engine.result(state);
    if (result.xs.length !== 369) throw new Error("Recovered " + result.xs.length + " abscissae");
    fs.writeFileSync(process.argv[3], engine.certText(state), {encoding: "utf8"});
    console.log("Generated " + result.xs.length + " abscissae and " + result.points + " points.");
}
