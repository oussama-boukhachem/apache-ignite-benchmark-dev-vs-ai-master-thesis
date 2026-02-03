# Apache Ignite Microbenchmark Setup Instructions

## Overview
Master thesis project: Comparing developer-written vs AI-generated microbenchmarks for Apache Ignite across 3 commits.

## Prerequisites

### 1. Java Version
- **Required**: JDK 8 (for older Apache Ignite commits)
- Set `JAVA_HOME` environment variable
- Verify: `java -version`

### 2. Maven Version
- **Required**: Maven 3.6.x or 3.8.x (compatible with older Ignite versions)
- Verify: `mvn -version`

### 3. Git Repository
- Clone Apache Ignite: `git clone https://github.com/apache/ignite.git`
- Navigate to repository: `cd ignite`

## Commits to Test

### Commit 1
- **Hash**: `b038730ee56a662f73e02bbec83eb1712180fa82`

### Commit 2
- **Hash**: `feba95348391938aa7bb32499c647103b6a0a16f`

### Commit 3
- **Hash**: `160dab09587a4c6ebdcfd71368360cfcb153575b`

## Microbenchmarks to Test

Target benchmarks (smoke test each to verify they work):
```
org.apache.ignite.internal.benchmarks.jmh.cache.JmhCacheBenchmark.get
org.apache.ignite.internal.benchmarks.jmh.cache.JmhCacheBenchmark.put
org.apache.ignite.internal.benchmarks.jmh.cache.JmhCacheLocksBenchmark.cacheLock
org.apache.ignite.internal.benchmarks.jmh.cache.JmhCacheLocksBenchmark.igniteLock
org.apache.ignite.internal.benchmarks.jmh.notify.JmhWaitStategyBenchmark.put
```

**Note**: Only benchmarks that pass the smoke test will be used for AI generation and full runs.

## Workflow for Each Commit

### Step 1: Switch to JDK 8
```bash
sudo update-alternatives --set java /usr/lib/jvm/java-8-openjdk-amd64/jre/bin/java
sudo update-alternatives --set javac /usr/lib/jvm/java-8-openjdk-amd64/bin/javac
java -version  # Verify Java 8 is active
mvn -version   # Check Maven version (3.6.x or 3.8.x)
```

### Step 2: Checkout Commit
```bash
git checkout <commit-hash>
git clean -fdx
```

### Step 3: Disable Obsolete Modules
Edit the root `pom.xml` and comment out obsolete modules in the `<modules>` section:
- Known problematic modules: `modules/jta`, `modules/hibernate-core`, `modules/web/ignite-websphere-test`
- **Note**: This varies by commit - check build errors to identify which modules fail

Example:
```xml
<modules>
    <!-- <module>modules/jta</module> -->
    <!-- <module>modules/hibernate-core</module> -->
    <!-- <module>modules/web/ignite-websphere-test</module> -->
</modules>
```

### Step 4: Build the Project
```bash
mvn clean install -DskipTests -Dmaven.javadoc.skip=true
```

### Step 5: Smoke Test Handwritten Benchmarks
Navigate to the benchmarks module:
```bash
cd modules/benchmarks
```

**Smoke Test Parameters**: `-f 1 -wi 0 -i 1 -bm ss -r 100ms`

Run each benchmark with smoke test args:
```bash
java -jar target/benchmarks.jar JmhCacheBenchmark.get -f 1 -wi 0 -i 1 -bm ss -r 100ms
```

**Document which benchmarks work** - only these will proceed to AI generation and full runs.

### Step 5: Generate AI Twin Benchmarks
For **ONLY the benchmarks that passed smoke test**:
- Analyze the handwritten benchmark code
- Use AI (LLM) to generate equivalent twin benchmark
- Place AI-generated benchmarks in separate directory: `modules/benchmarks/src/main/java/org/apache/ignite/internal/benchmarks/jmh/ai/`
- Ensure same test scenarios, parameters, and methodology

### Step 6: Prepare System for Full Run
Execute system preparation script to reduce noise:
```bash
# Disable Turbo Boost
echo 1 | sudo tee /sys/devices/system/cpu/intel_pstate/no_turbo

# Disable Hyper-Threading (adjust CPU numbers for your system)
for cpu in {18..35}; do 
    echo 0 | sudo tee /sys/devices/system/cpu/cpu$cpu/online
done

# Disable ASLR
echo 0 | sudo tee /proc/sys/kernel/randomize_va_space

# Stop non-essential services
sudo systemctl stop bluetooth.service cups.service cups-browsed.service
sudo systemctl stop fwupd.service ModemManager.service
sudo systemctl stop switcheroo-control.service upower.service
```

### Step 7: Run Full Benchmarks (Handwritten + AI)
**Production Parameters**: `-f 10 -i 3000 -wi 0 -bm ss -tu ms`

Run handwritten benchmarks:
```bash
java -jar target/benchmarks.jar JmhCacheBenchmark.get -f 10 -i 3000 -wi 0 -bm ss -tu ms -rf json -rff results_handwritten_get.json
```

Run AI-generated benchmarks:
```bash
java -jar target/benchmarks.jar AiJmhCacheBenchmark.get -f 10 -i 3000 -wi 0 -bm ss -tu ms -rf json -rff results_ai_get.json
```

### Step 8: Restore System
```bash
# Re-enable Hyper-Threading
for cpu in {18..35}; do 
    echo 1 | sudo tee /sys/devices/system/cpu/cpu$cpu/online
done

# Re-enable Turbo Boost
echo 0 | sudo tee /sys/devices/system/cpu/intel_pstate/no_turbo

# Re-enable ASLR
echo 2 | sudo tee /proc/sys/kernel/randomize_va_space

# Start services
sudo systemctl start bluetooth.service cups.service cups-browsed.service
sudo systemctl start fwupd.service ModemManager.service
sudo systemctl start switcheroo-control.service upower.service
```

### Step 9: Save Results
Save results with clear naming convention:
- Handwritten: `results_<commit-short>_handwritten_<benchmark-name>.json`
- AI: `results_<commit-short>_ai_<benchmark-name>.json`

Example: 
- `results_b038730_handwritten_JmhCacheBenchmark_get.json`
- `results_b038730_ai_JmhCacheBenchmark_get.json`

## Running All Benchmarks at Once

Create a benchmark list file `benchmark-list.txt` with only the benchmarks that passed smoke test:
```
JmhCacheBenchmark.get
JmhCacheBenchmark.put
JmhCacheLocksBenchmark.igniteLock
```

Run all handwritten benchmarks:
```bash
java -jar target/benchmarks.jar -f 10 -i 3000 -wi 0 -bm ss -tu ms -rf json -rff results_handwritten.json @benchmark-list.txt
```

Run all AI benchmarks:
```bash
java -jar target/benchmarks.jar -f 10 -i 3000 -wi 0 -bm ss -tu ms -rf json -rff results_ai.json @ai-benchmark-list.txt
```

## AI Microbenchmark Generation Phase

### Phase Overview
For each commit, generate AI twins **ONLY for benchmarks that passed smoke test**.

### Step 1: Analyze Handwritten Benchmarks
- Review the existing benchmark code that passed smoke test
- Understand test scenarios, setup/teardown, parameters, and methodology
- Document key aspects: cache configuration, threading, measurement approach

### Step 2: Generate AI Benchmarks
- Use AI/LLM prompt engineering to generate equivalent benchmarks
- Ensure same test conditions, parameters, and JMH annotations
- Place in separate package: `org.apache.ignite.internal.benchmarks.jmh.ai`
- Document the prompt used for reproducibility

### Step 3: Integrate AI Benchmarks
- Add AI benchmark classes to: `modules/benchmarks/src/main/java/org/apache/ignite/internal/benchmarks/jmh/ai/`
- Rebuild the project: `mvn clean install -DskipTests`
- Rebuild benchmarks JAR: `cd modules/benchmarks && mvn clean package -DskipTests`

### Step 4: Smoke Test AI Benchmarks
Verify AI benchmarks run correctly with quick parameters:
```bash
java -jar target/benchmarks.jar AiJmhCacheBenchmark.get -f 1 -wi 0 -i 1 -bm ss -r 100ms
```

### Step 5: Run Full AI Benchmarks
Use production parameters alongside handwritten benchmarks (Step 7 above).

## Troubleshooting

### Build Failures
- Check Java version compatibility
- Disable problematic modules in pom.xml
- Use `-DskipTests` to skip test compilation
- Use `-Dmaven.javadoc.skip=true` to skip javadoc generation

### Module Not Found Errors
- Ensure the benchmarks module exists in the specific commit
- Path might vary: `modules/jmh-benchmarks` or `modules/benchmarks`

### OutOfMemory Errors
```bash
export MAVEN_OPTS="-Xmx12g -XX:MaxPermSize=1g"
```

## Results Organization

Create directory structure for each commit:
```
results/
├── commit1_b038730/
│   ├── handwritten/
│   │   ├── results_JmhCacheBenchmark_get.json
│   │   ├── results_JmhCacheBenchmark_put.json
│   │   └── results_JmhCacheLocksBenchmark_igniteLock.json
│   └── ai/
│       ├── results_AiJmhCacheBenchmark_get.json
│       ├── results_AiJmhCacheBenchmark_put.json
│       └── results_AiJmhCacheLocksBenchmark_igniteLock.json
├── commit2_feba953/
│   ├── handwritten/
│   └── ai/
└── commit3_160dab0/
    ├── handwritten/
    └── ai/
```

## Workflow Summary

**For Each of 3 Commits:**
1. ✓ Checkout commit & clean workspace
2. ✓ Comment out problematic modules in pom.xml
3. ✓ Build project (`mvn clean install -DskipTests`)
4. ✓ Smoke test all handwritten benchmarks (`-f 1 -wi 0 -i 1 -bm ss -r 100ms`)
5. ✓ **Note which benchmarks pass** smoke test
6. ✓ Generate AI twins **ONLY for passing benchmarks**
7. ✓ Rebuild with AI benchmarks
8. ✓ Prepare system (disable turbo, HT, ASLR, services)
9. ✓ Run full benchmarks for handwritten + AI (`-f 10 -i 3000 -wi 0 -bm ss -tu ms`)
10. ✓ Restore system
11. ✓ Save results with proper naming
12. ✓ Move to next commit

## Comparison Analysis

After collecting all results:
- Compare handwritten vs AI performance metrics (mean, p50, p95, p99)
- Compare code quality, maintainability, correctness
- Analyze variance and statistical significance
- Document differences in implementation approaches
- Evaluate AI's ability to replicate human-written benchmarks

## Notes
- Always use `git clean -fdx` between checkouts to ensure clean state
- Document any pom.xml modifications made for each commit
- Keep track of which benchmarks succeeded/failed per commit
- Save build logs for reference
