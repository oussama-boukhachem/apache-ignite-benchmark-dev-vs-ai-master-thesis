# Build Issues and Fixes for Apache Ignite Commits

This document tracks all issues encountered and fixes applied when building and testing the benchmark modules across different commits.

---

## Commit 1: b038730ee56a662f73e02bbec83eb1712180fa82

**Date:** 2017-11-08  
**Ignite Version:** 1.8.0-SNAPSHOT

### Issues Encountered

1. **JDK Version Incompatibility**
   - **Problem:** Project requires JDK 8, system had JDK 11 as default
   - **Error:** Compilation errors due to Java version mismatch
   - **Fix:** Switched to JDK 8 using `update-alternatives`
   ```bash
   sudo update-alternatives --set java /usr/lib/jvm/java-8-openjdk-amd64/jre/bin/java
   sudo update-alternatives --set javac /usr/lib/jvm/java-8-openjdk-amd64/bin/javac
   ```

2. **Module `modules/jta` Build Failure**
   - **Problem:** JTA module failed to build with missing dependencies
   - **Fix:** Commented out in root `pom.xml`
   ```xml
   <!--<module>modules/jta</module>-->
   ```

3. **Module `modules/web/ignite-websphere-test` Build Failure**
   - **Problem:** Websphere test module build failures
   - **Fix:** Commented out in root `pom.xml`
   ```xml
   <!--<module>modules/web/ignite-websphere-test</module>-->
   ```

4. **Test Compilation Errors in ignite-indexing**
   - **Problem:** Test classes failed to compile
   - **Fix:** Used `-Dmaven.test.skip=true` instead of `-DskipTests` to skip test compilation entirely

5. **Javadoc Build Failures**
   - **Problem:** Javadoc generation errors
   - **Fix:** Added `-Dmaven.javadoc.skip=true` to Maven command

### Final Build Command
```bash
mvn clean install -Dmaven.test.skip=true -Dmaven.javadoc.skip=true
```

### Benchmark Execution Issues

6. **OutOfMemoryError During Full Benchmark Run**
   - **Problem:** First attempt to run full benchmarks (3000 iterations × 10 forks) crashed with `java.lang.OutOfMemoryError: Java heap space` during result aggregation
   - **Location:** `org.openjdk.jmh.util.SampleBuffer.addAll`
   - **Fix:** Increased JVM heap size from default to 6GB-12GB
   ```bash
   java -Xms6g -Xmx12g -cp "..." org.openjdk.jmh.Main ...
   ```

### Modified Files
- `/home/amesso/Desktop/thesis/2026repos/1pair/commit1_b038730/source/pom.xml`
  - Line ~65: Commented `<module>modules/jta</module>`
  - Line ~90: Commented `<module>modules/web/ignite-websphere-test</module>`

---

## Commit 2: feba953483 (IGNITE-3920)

**Date:** 2016-11-14  
**Ignite Version:** 2.0.0-SNAPSHOT

### Issues Encountered

1. **Maven HTTP Repository Blocker**
   - **Problem:** Maven 3.8.7+ blocks insecure HTTP repositories by default. Build failed with:
     ```
     Could not transfer artifact ... from/to maven-default-http-blocker (http://0.0.0.0/)
     Blocked mirror for repositories: [h2database.com (http://h2database.com/m2-repo), 
     apache.snapshots (http://repository.apache.org/snapshots)]
     ```
   - **Root Cause:** Maven 3.8.1+ introduced security feature blocking HTTP repos
   - **Fix:** Created `~/.m2/settings.xml` to override the blocker
   ```xml
   <settings>
     <mirrors>
       <mirror>
         <id>maven-default-http-blocker</id>
         <mirrorOf>dummy</mirrorOf>
         <name>Dummy mirror to override</name>
         <url>http://0.0.0.0/</url>
         <blocked>false</blocked>
       </mirror>
     </mirrors>
   </settings>
   ```

2. **Module `modules/log4j` Build Failure**
   - **Problem:** Failed with dependency resolution error:
     ```
     Could not resolve dependencies for project org.apache.ignite:ignite-log4j
     Could not find artifact org.apache.ignite:ignite-core:jar:tests:2.0.0-SNAPSHOT
     ```
   - **Fix:** Commented out in root `pom.xml`
   ```xml
   <!--<module>modules/log4j</module>-->
   ```

3. **Module `modules/jta` Build Failure**
   - **Problem:** Similar to commit1, JTA module build failures
   - **Fix:** Commented out in root `pom.xml`
   ```xml
   <!--<module>modules/jta</module>-->
   ```

4. **Module `modules/web/ignite-websphere-test` Build Failure**
   - **Problem:** Websphere test module issues (same as commit1)
   - **Fix:** Commented out in root `pom.xml`
   ```xml
   <!--<module>modules/web/ignite-websphere-test</module>-->
   ```

5. **Module `ignite-indexing` Build Failure**
   - **Problem:** Benchmarks module depends on `ignite-indexing`, but indexing module requires test artifacts:
     ```
     Could not find artifact org.apache.ignite:ignite-core:jar:tests:2.0.0-SNAPSHOT
     ```
   - **Analysis:** Indexing module needs test-scoped dependencies that aren't available
   - **Fix:** Removed `ignite-indexing` dependency from benchmarks `pom.xml`
   ```xml
   <!--<dependency>
       <groupId>org.apache.ignite</groupId>
       <artifactId>ignite-indexing</artifactId>
       <version>${project.version}</version>
   </dependency>-->
   ```

### Build Strategy Used

Instead of full reactor build (which kept failing), used targeted build approach:

1. **Built core module first:**
   ```bash
   cd modules/core
   mvn clean install -Dmaven.test.skip=true -Dmaven.javadoc.skip=true
   ```

2. **Built benchmarks module directly:**
   ```bash
   cd modules/benchmarks
   mvn clean package -Dmaven.test.skip=true
   mvn dependency:build-classpath -Dmdep.outputFile=cp.txt
   ```

### Modified Files
- `/home/amesso/Desktop/thesis/2026repos/1pair/commit2_feba953/source/pom.xml`
  - Line ~65: Commented `<module>modules/jta</module>`
  - Line ~68: Commented `<module>modules/log4j</module>`
  - Line ~90: Commented `<module>modules/web/ignite-websphere-test</module>`

- `/home/amesso/Desktop/thesis/2026repos/1pair/commit2_feba953/source/modules/benchmarks/pom.xml`
  - Lines 51-55: Commented out `ignite-indexing` dependency

- `~/.m2/settings.xml` (created new file)
  - Added mirror configuration to allow HTTP repositories

---

## Common Patterns Across Commits

### Required Environment
- **JDK:** Version 8 (OpenJDK 1.8.0_472)
- **Maven:** 3.8.7
- **System:** Ubuntu Linux

### Common Build Flags
- `-Dmaven.test.skip=true` - Skip test compilation (not just execution)
- `-Dmaven.javadoc.skip=true` - Skip javadoc generation

### Benchmark Execution Method
Both commits use classpath-based execution (not fat JAR):
```bash
java -Xms6g -Xmx12g \
  -cp "$(cat cp.txt):target/ignite-benchmarks-*.jar" \
  org.openjdk.jmh.Main \
  <benchmark-name> \
  -f 10 -i 3000 -r 100ms -wi 0 -bm sample -tu ms \
  -rf json -rff results.json
```

### Working Benchmarks (Both Commits)
✓ JmhCacheBenchmark.get  
✓ JmhCacheBenchmark.put  
✓ JmhParkVsNotifyBenchmark.condition  
✓ JmhParkVsNotifyBenchmark.park

---

## Key Differences Between Commits

| Aspect | Commit 1 (b038730) | Commit 2 (feba953) |
|--------|-------------------|-------------------|
| Ignite Version | 1.8.0-SNAPSHOT | 2.0.0-SNAPSHOT |
| Maven HTTP Issue | Not present | Required settings.xml fix |
| Log4j Module | Not problematic | Had to comment out |
| Indexing Dependency | Required by benchmarks | Had to remove from benchmarks |
| Build Complexity | Full reactor build worked | Required targeted module builds |
| Benchmark Performance | ~0.002 s/op (get/put) | ~0.005-0.008 s/op (get/put) |

---

## Lessons Learned

1. **Always check JDK version first** - Many older Ignite versions require JDK 8
2. **Maven 3.8.1+ HTTP blocking** - Need settings.xml override for older projects using HTTP repos
3. **Test artifacts dependencies** - Can cause circular dependency issues; sometimes need to remove
4. **Targeted builds** - When full reactor fails, build critical modules individually
5. **Heap sizing for benchmarks** - Sample mode with high iterations needs significant memory (6-12GB)
6. **Module dependencies** - Some modules are problematic across versions (jta, websphere-test)

---

## Next Steps for Commit 3

Expected issues to check:
1. JDK version requirement
2. Maven HTTP blocker (settings.xml already configured)
3. Problematic modules (jta, log4j, websphere-test)
4. Indexing dependency in benchmarks
5. Test artifact dependencies

Will document any new issues discovered during commit3 build process.
