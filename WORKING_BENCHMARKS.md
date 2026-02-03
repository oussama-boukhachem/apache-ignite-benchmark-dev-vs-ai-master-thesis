# Working Microbenchmarks Across Commits

This document tracks which microbenchmarks successfully passed smoke tests for each Apache Ignite commit.

## Commit 1: b038730ee56a662f73e02bbec83eb1712180fa82

**Date:** 2017-11-08  
**Branch:** master  
**Status:** Smoke tested ✓

### Working Benchmarks (4 total)

| Benchmark Class | Method | Package | Smoke Test Result |
|----------------|--------|---------|-------------------|
| JmhCacheBenchmark | get | org.apache.ignite.internal.benchmarks.jmh.cache | ✓ Pass (0.002 s/op) |
| JmhCacheBenchmark | put | org.apache.ignite.internal.benchmarks.jmh.cache | ✓ Pass (0.002 s/op) |
| JmhParkVsNotifyBenchmark | condition | org.apache.ignite.internal.benchmarks.jmh.notify | ✓ Pass (2.403 μs/op) |
| JmhParkVsNotifyBenchmark | park | org.apache.ignite.internal.benchmarks.jmh.notify | ✓ Pass (7.055 μs/op) |

### Notes
- Build required commenting out: `modules/jta` and `modules/web/ignite-websphere-test`
- JDK 8 required
- Maven flags: `-Dmaven.test.skip=true -Dmaven.javadoc.skip=true`

---

## Commit 2: feba953483 (IGNITE-3920)

**Date:** 2016-11-14  
**Branch:** master  
**Status:** Smoke tested ✓

### Working Benchmarks (9 total)

| Benchmark Class | Method | Package | Smoke Test Result |
|----------------|--------|---------|-------------------|
| JmhCacheBenchmark | get | org.apache.ignite.internal.benchmarks.jmh.cache | ✓ Pass (0.005 s/op) |
| JmhCacheBenchmark | put | org.apache.ignite.internal.benchmarks.jmh.cache | ✓ Pass (0.008 s/op) |
| JmhParkVsNotifyBenchmark | condition | org.apache.ignite.internal.benchmarks.jmh.notify | ✓ Pass |
| JmhParkVsNotifyBenchmark | park | org.apache.ignite.internal.benchmarks.jmh.notify | ✓ Pass |
| JmhFutureAdapterBenchmark | completeFutureGet | org.apache.ignite.internal.benchmarks.jmh.future | ✓ Pass (0.001 s/op) |
| JmhFutureAdapterBenchmark | testSimpleGet | org.apache.ignite.internal.benchmarks.jmh.future | ✓ Pass (0.001 s/op) |
| JmhFutureAdapterBenchmark | testSimpleGetWithListener | org.apache.ignite.internal.benchmarks.jmh.future | ✓ Pass (0.001 s/op) |
| JmhIncrementBenchmark | increment | org.apache.ignite.internal.benchmarks.jmh.misc | ✓ Pass (≈ 10⁻⁵ s/op) |
| JmhIncrementBenchmark | threadLocalIncrement | org.apache.ignite.internal.benchmarks.jmh.misc | ✓ Pass (≈ 10⁻⁵ s/op) |

### Failed/Hanging Benchmarks
- JmhWaitStategyBenchmark (hangs during execution)

### Notes
- Build required commenting out: `modules/jta`, `modules/log4j`, `modules/web/ignite-websphere-test`
- Indexing dependency removed from benchmarks pom.xml
- Created `~/.m2/settings.xml` to allow HTTP repositories
- JDK 8 required
- Maven flags: `-Dmaven.test.skip=true`

---

## Commit 3: 160dab0958 (IGNITE-5859)

**Date:** 2017-08-01  
**Branch:** master  
**Status:** Smoke tested ✓

### Working Benchmarks (9 total)

| Benchmark Class | Method | Package | Smoke Test Result |
|----------------|--------|---------|-------------------|
| JmhCacheBenchmark | get | org.apache.ignite.internal.benchmarks.jmh.cache | ✓ Pass (0.004 s/op) |
| JmhCacheBenchmark | put | org.apache.ignite.internal.benchmarks.jmh.cache | ✓ Pass (0.007 s/op) |
| JmhParkVsNotifyBenchmark | condition | org.apache.ignite.internal.benchmarks.jmh.notify | ✓ Pass (3.364 μs/op) |
| JmhParkVsNotifyBenchmark | park | org.apache.ignite.internal.benchmarks.jmh.notify | ✓ Pass (25.414 μs/op) |
| JmhFutureAdapterBenchmark | completeFutureGet | org.apache.ignite.internal.benchmarks.jmh.future | ✓ Pass (0.002 s/op) |
| JmhFutureAdapterBenchmark | testSimpleGet | org.apache.ignite.internal.benchmarks.jmh.future | ✓ Pass (0.001 s/op) |
| JmhFutureAdapterBenchmark | testSimpleGetWithListener | org.apache.ignite.internal.benchmarks.jmh.future | ✓ Pass (0.001 s/op) |
| JmhIncrementBenchmark | increment | org.apache.ignite.internal.benchmarks.jmh.misc | ✓ Pass (≈ 10⁻⁵ s/op) |
| JmhIncrementBenchmark | threadLocalIncrement | org.apache.ignite.internal.benchmarks.jmh.misc | ✓ Pass (≈ 10⁻⁵ s/op) |

### Failed/Hanging Benchmarks
- JmhCacheLocksBenchmark (hangs during execution)
- JmhWaitStategyBenchmark (hangs during execution)

### Notes
- Build required commenting out: `modules/jta`, `modules/log4j`, `modules/web/ignite-websphere-test`
- Built benchmarks module directly (no full reactor build needed)
- Used Maven settings.xml to allow HTTP repositories (from commit2)
- JDK 8 already configured from previous commits
- Build time: 2.869s
- Version: Ignite 2.2.0-SNAPSHOT

---

## Summary

| Commit | Total Working | Cache | Notify | Future | Increment | Other |
|--------|---------------|-------|--------|--------|-----------|-------|
| b038730 (2017-11-08) | 4 | 2 | 2 | - | - | 0 |
| feba953 (2016-11-14) | 9 | 2 | 2 | 3 | 2 | 0 |
| 160dab0 (2017-08-01) | 9 | 2 | 2 | 3 | 2 | 0 |

**Notes:**
- **Commit 1 (oldest codebase, Nov 2017):** Only has 4 benchmarks total. This is the most recent commit but has the fewest benchmarks.
- **Commits 2 & 3 (2016 and Aug 2017):** Have identical working benchmarks (9 each) - includes Future and Increment benchmarks not present in Commit 1.
- **Common across all commits:** JmhCacheBenchmark (get/put) and JmhParkVsNotifyBenchmark (condition/park) - 4 benchmarks.
- **JmhWaitStategyBenchmark:** Present in all commits but hangs during execution in all of them.
- **JmhCacheLocksBenchmark:** Only present in Commit 3, but hangs during execution.
