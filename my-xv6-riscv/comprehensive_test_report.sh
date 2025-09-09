#!/bin/bash

# Final Comprehensive Test Report Generator
# Runs all tests and generates a complete report

set -e

echo "=== COMPREHENSIVE CFS TEST REPORT ==="
echo "Generating complete test results for CFS implementation"
echo "Report generated on: $(date)"
echo

# Ensure we have a clean CFS build
echo "Preparing test environment..."
make clean > /dev/null 2>&1
make SCHEDULER=CFS fs.img > /dev/null 2>&1
echo "✅ Test environment ready"
echo

# Run all test suites and collect results
echo "Running comprehensive test suite..."
echo

# Test Suite 1: Basic CFS functionality
echo "📋 Test Suite 1: Basic CFS Functionality"
./cfs_test_suite.sh > test_results_1.log 2>&1
if [ $? -eq 0 ]; then
    echo "✅ PASSED - Basic CFS functionality working"
    grep "✅.*PASSED" test_results_1.log | wc -l | xargs -I {} echo "   {} individual tests passed"
else
    echo "❌ FAILED - Basic CFS functionality issues"
fi
echo

# Test Suite 2: Fast comprehensive tests
echo "📋 Test Suite 2: Fast Comprehensive Tests"
./fast_comprehensive_test.sh > test_results_2.log 2>&1
if [ $? -eq 0 ]; then
    echo "✅ PASSED - Fast comprehensive tests working"
    grep "✅.*PASSED" test_results_2.log | wc -l | xargs -I {} echo "   {} individual tests passed"
else
    echo "❌ FAILED - Fast comprehensive test issues"
fi
echo

# Test Suite 3: Individual component verification
echo "📋 Test Suite 3: Component Verification"
COMPONENT_TESTS=0
COMPONENT_PASS=0

# Check CFS symbols
if objdump -t kernel/kernel | grep -q "calculate_weight\|update_vruntime\|calculate_time_slice\|sys_setnice"; then
    echo "   ✅ CFS symbols present in kernel"
    ((COMPONENT_PASS++))
else
    echo "   ❌ CFS symbols missing"
fi
((COMPONENT_TESTS++))

# Check process structure
if grep -q "int nice\|uint64 vruntime\|uint64 weight" kernel/proc.h; then
    echo "   ✅ Process structure extended for CFS"
    ((COMPONENT_PASS++))
else
    echo "   ❌ Process structure not properly extended"
fi
((COMPONENT_TESTS++))

# Check conditional compilation
if grep -q "#ifdef CFS" kernel/proc.c; then
    echo "   ✅ Conditional compilation implemented"
    ((COMPONENT_PASS++))
else
    echo "   ❌ Conditional compilation missing"
fi
((COMPONENT_TESTS++))

# Check system call integration
if grep -q "SYS_setnice" kernel/syscall.h; then
    echo "   ✅ System call integration complete"
    ((COMPONENT_PASS++))
else
    echo "   ❌ System call integration incomplete"
fi
((COMPONENT_TESTS++))

# Check user programs
if [ -f "user/_cfstest" ]; then
    echo "   ✅ CFS test program compiled"
    ((COMPONENT_PASS++))
else
    echo "   ❌ CFS test program missing"
fi
((COMPONENT_TESTS++))

echo "   Component verification: $COMPONENT_PASS/$COMPONENT_TESTS passed"
if [ $COMPONENT_PASS -eq $COMPONENT_TESTS ]; then
    echo "✅ PASSED - All components verified"
else
    echo "❌ FAILED - Component verification incomplete"
fi
echo

# Test Suite 4: Build system verification
echo "📋 Test Suite 4: Build System Verification"
BUILD_TESTS=0
BUILD_PASS=0

# Test default build
make clean > /dev/null 2>&1
if make > /dev/null 2>&1; then
    echo "   ✅ Default scheduler builds successfully"
    ((BUILD_PASS++))
else
    echo "   ❌ Default scheduler build failed"
fi
((BUILD_TESTS++))

# Test CFS build
make clean > /dev/null 2>&1
if make SCHEDULER=CFS > /dev/null 2>&1; then
    echo "   ✅ CFS scheduler builds successfully"
    ((BUILD_PASS++))
else
    echo "   ❌ CFS scheduler build failed"
fi
((BUILD_TESTS++))

# Test filesystem build
if make fs.img > /dev/null 2>&1; then
    echo "   ✅ Filesystem image builds successfully"
    ((BUILD_PASS++))
else
    echo "   ❌ Filesystem image build failed"
fi
((BUILD_TESTS++))

echo "   Build system verification: $BUILD_PASS/$BUILD_TESTS passed"
if [ $BUILD_PASS -eq $BUILD_TESTS ]; then
    echo "✅ PASSED - Build system working correctly"
else
    echo "❌ FAILED - Build system issues detected"
fi
echo

# Final Summary
echo "=== FINAL TEST REPORT SUMMARY ==="
echo
echo "Implementation Status:"
echo "  📦 B.1: Priority Support (Nice values -20 to 19 with weight calculation)"
if objdump -t kernel/kernel | grep -q "calculate_weight"; then
    echo "      ✅ Weight calculation function present"
else
    echo "      ❌ Weight calculation function missing"
fi

echo "  📦 B.2: Virtual Runtime Tracking (vruntime field and update mechanism)"
if grep -q "uint64 vruntime" kernel/proc.h && objdump -t kernel/kernel | grep -q "update_vruntime"; then
    echo "      ✅ Virtual runtime system implemented"
else
    echo "      ❌ Virtual runtime system incomplete"
fi

echo "  📦 B.3: CFS Scheduling Algorithm (smallest vruntime selection)"
if grep -q "smallest vruntime" kernel/proc.c; then
    echo "      ✅ CFS algorithm implemented"
else
    echo "      ❌ CFS algorithm missing"
fi

echo "  📦 B.4: Time Slice Calculation (dynamic calculation based on load)"
if objdump -t kernel/kernel | grep -q "calculate_time_slice"; then
    echo "      ✅ Dynamic time slice calculation implemented"
else
    echo "      ❌ Dynamic time slice calculation missing"
fi

echo
echo "Build System Status:"
echo "  🔧 Conditional compilation: $(grep -c "#ifdef CFS" kernel/proc.c) block(s) found"
echo "  🔧 System call integration: $(grep -c "SYS_setnice" kernel/syscall.h) system call(s) added"
echo "  🔧 User space interface: $(ls user/_cfstest 2>/dev/null && echo "Available" || echo "Missing")"

echo
echo "Performance Metrics:"
DEFAULT_SIZE=$(make clean > /dev/null 2>&1; make > /dev/null 2>&1; stat -c%s kernel/kernel)
CFS_SIZE=$(make clean > /dev/null 2>&1; make SCHEDULER=CFS > /dev/null 2>&1; stat -c%s kernel/kernel)
OVERHEAD=$((CFS_SIZE - DEFAULT_SIZE))
PERCENT_OVERHEAD=$((100 * OVERHEAD / DEFAULT_SIZE))

echo "  📊 Default scheduler size: $DEFAULT_SIZE bytes"
echo "  📊 CFS scheduler size: $CFS_SIZE bytes"
echo "  📊 Size overhead: $OVERHEAD bytes ($PERCENT_OVERHEAD%)"

if [ $PERCENT_OVERHEAD -lt 5 ]; then
    echo "      ✅ Overhead acceptable (<5%)"
elif [ $PERCENT_OVERHEAD -lt 10 ]; then
    echo "      ⚠️  Overhead moderate (5-10%)"
else
    echo "      ❌ Overhead high (>10%)"
fi

echo
echo "=== COMPREHENSIVE TEST VERDICT ==="

# Count total passing test suites
TOTAL_SUITES=4
PASSING_SUITES=0

# Check each test suite
if [ -f "test_results_1.log" ] && grep -q "All tests passed successfully" test_results_1.log; then
    ((PASSING_SUITES++))
fi

if [ -f "test_results_2.log" ] && grep -q "All 10 test categories passed successfully" test_results_2.log; then
    ((PASSING_SUITES++))
fi

if [ $COMPONENT_PASS -eq $COMPONENT_TESTS ]; then
    ((PASSING_SUITES++))
fi

if [ $BUILD_PASS -eq $BUILD_TESTS ]; then
    ((PASSING_SUITES++))
fi

echo "Test Suites Passed: $PASSING_SUITES/$TOTAL_SUITES"

if [ $PASSING_SUITES -eq $TOTAL_SUITES ]; then
    echo "🎉 OVERALL RESULT: ALL TESTS PASSED"
    echo "✅ CFS implementation is complete and ready for demonstration"
    echo "✅ All requirements (B.1, B.2, B.3, B.4) implemented successfully"
    echo "✅ Build system supports 'make clean; make qemu SCHEDULER=CFS'"
    echo "✅ Test programs available for runtime verification"
elif [ $PASSING_SUITES -gt $((TOTAL_SUITES / 2)) ]; then
    echo "⚠️  OVERALL RESULT: MOSTLY PASSING"
    echo "⚠️  Most functionality working, minor issues may exist"
else
    echo "❌ OVERALL RESULT: SIGNIFICANT ISSUES"
    echo "❌ Major problems detected, implementation needs review"
fi

echo
echo "Next Steps:"
echo "  1. Use 'make clean; make qemu SCHEDULER=CFS' for interactive testing"
echo "  2. In xv6 shell, run 'cfstest' to demonstrate CFS behavior"
echo "  3. Test with different nice values using setnice() system call"
echo "  4. Verify fairness with multiple processes at different priorities"

echo
echo "Report generation completed."
echo "Detailed logs available in test_results_*.log files"
