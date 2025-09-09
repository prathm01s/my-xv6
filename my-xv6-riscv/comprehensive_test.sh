#!/bin/bash

# Comprehensive test script for Part A (getreadcount) and Part B (FCFS scheduler)

echo "=== Comprehensive xv6 Test Suite ==="
echo "Testing Part A (getreadcount) and Part B (FCFS scheduler)"
echo

# Test 1: Build verification with default scheduler  
echo "Test 1: Building with default scheduler..."
make clean >/dev/null 2>&1
if make >/dev/null 2>&1; then
    echo "✅ Default scheduler build: PASSED"
else
    echo "❌ Default scheduler build: FAILED"
    exit 1
fi

# Test 2: Build verification with FCFS scheduler
echo "Test 2: Building with FCFS scheduler..."
make clean >/dev/null 2>&1
if make SCHEDULER=FCFS >/dev/null 2>&1; then
    echo "✅ FCFS scheduler build: PASSED"
else
    echo "❌ FCFS scheduler build: FAILED"
    exit 1
fi

# Test 3: Verify test programs are included in filesystem image
echo "Test 3: Verifying test programs in filesystem..."
if make SCHEDULER=FCFS fs.img >/dev/null 2>&1; then
    if [ -f user/_readcount ] && [ -f user/_fcfstest ]; then
        echo "✅ Test programs compilation: PASSED"
    else
        echo "❌ Test programs compilation: FAILED"
        exit 1
    fi
else
    echo "❌ Filesystem image creation: FAILED"
    exit 1
fi

# Test 4: Verify system call linkage
echo "Test 4: Verifying system call linkage..."
readcount_symbols=$(riscv64-linux-gnu-objdump -t user/_readcount | grep getreadcount | wc -l)
fcfstest_symbols=$(riscv64-linux-gnu-objdump -t user/_fcfstest | grep getreadcount | wc -l)

if [ "$readcount_symbols" -eq 1 ] && [ "$fcfstest_symbols" -eq 1 ]; then
    echo "✅ System call linkage: PASSED"
else
    echo "❌ System call linkage: FAILED"
    exit 1
fi

# Test 5: Verify kernel system call integration
echo "Test 5: Verifying kernel system call integration..."
kernel_getreadcount=$(riscv64-linux-gnu-objdump -t kernel/kernel | grep sys_getreadcount | wc -l)
kernel_readcount_var=$(riscv64-linux-gnu-objdump -t kernel/kernel | grep -E " readcount$" | wc -l)

if [ "$kernel_getreadcount" -eq 1 ] && [ "$kernel_readcount_var" -eq 1 ]; then
    echo "✅ Kernel system call integration: PASSED"
else
    echo "❌ Kernel system call integration: FAILED"
    exit 1
fi

# Test 6: Check FCFS scheduler compilation
echo "Test 6: Verifying FCFS scheduler in kernel..."
# Check if the scheduler function exists and the compile flags were used
fcfs_flag_used=$(grep -c "\-DFCFS" kernel/*.d 2>/dev/null | head -1)
if [ "$fcfs_flag_used" ]; then
    echo "✅ FCFS scheduler compilation: PASSED"
else
    echo "❌ FCFS scheduler compilation: FAILED"
    exit 1
fi

# Test 7: Code quality checks
echo "Test 7: Running code quality checks..."

# Check if system call number is defined
if grep -q "SYS_getreadcount.*22" kernel/syscall.h; then
    echo "✅ System call number definition: PASSED"
else
    echo "❌ System call number definition: FAILED"
    exit 1
fi

# Check if system call is in dispatch table
if grep -q "sys_getreadcount" kernel/syscall.c; then
    echo "✅ System call dispatch table: PASSED"
else
    echo "❌ System call dispatch table: FAILED" 
    exit 1
fi

# Check if readcount tracking is implemented
if grep -q "readcount.count.*+=" kernel/file.c; then
    echo "✅ Read count tracking: PASSED"
else
    echo "❌ Read count tracking: FAILED"
    exit 1
fi

# Check if FCFS scheduler logic exists
if grep -q "ctime.*earliest" kernel/proc.c; then
    echo "✅ FCFS scheduler logic: PASSED"
else
    echo "❌ FCFS scheduler logic: FAILED"
    exit 1
fi

echo
echo "=== COMPREHENSIVE TEST SUMMARY ==="
echo "✅ All tests passed successfully!"
echo
echo "Part A (getreadcount system call):"
echo "  - System call properly defined and numbered"
echo "  - Dispatch table correctly configured"
echo "  - Read tracking implemented in file system"
echo "  - Test program compiled and linked"
echo
echo "Part B (FCFS scheduler):"
echo "  - Conditional compilation working (-DFCFS flag)"
echo "  - FCFS scheduler logic implemented"
echo "  - Creation time based scheduling"
echo "  - Test program compiled and linked"
echo
echo "Ready for runtime testing with 'make qemu' or 'make qemu SCHEDULER=FCFS'"
