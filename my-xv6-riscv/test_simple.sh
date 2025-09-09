#!/bin/bash

# Simple test script for the readcount system call

cd /home/prathm_s/xv6-riscv

echo "Building xv6..."
make clean > /dev/null 2>&1
make > /dev/null 2>&1

if [ $? -ne 0 ]; then
    echo "Build failed!"
    exit 1
fi

echo "Build successful!"

echo "Testing readcount implementation..."

# Create a temporary script to send commands to QEMU
cat > test_commands.txt << 'EOF'
readcount
EOF

echo "Starting xv6 in QEMU..."
echo "Running readcount test program..."

# Run QEMU with our test
timeout 30s expect -c "
spawn make qemu
expect \"$ \"
send \"readcount\r\"
expect {
    \"Test PASSED\" { 
        puts \"✓ Test PASSED!\"
        exit 0 
    }
    \"Test FAILED\" { 
        puts \"✗ Test FAILED!\"
        exit 1 
    }
    timeout { 
        puts \"✗ Test timed out\"
        exit 1 
    }
}
send \"\032\"
expect eof
"

RESULT=$?

echo "Test completed with exit code: $RESULT"

if [ $RESULT -eq 0 ]; then
    echo "✓ All tests passed!"
else
    echo "✗ Some tests failed!"
fi

exit $RESULT
