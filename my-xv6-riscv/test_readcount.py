#!/usr/bin/env python3

import subprocess
import sys
import time
import pexpect

def test_readcount():
    """Test the readcount system call implementation"""
    
    # Start xv6 with QEMU
    proc = pexpect.spawn('make qemu', cwd='/home/prathm_s/xv6-riscv', timeout=30)
    
    try:
        # Wait for the shell prompt
        proc.expect('$ ', timeout=10)
        print("✓ xv6 booted successfully")
        
        # Run our readcount test program
        proc.sendline('readcount')
        
        # Look for expected output patterns
        index = proc.expect(['Initial read count:', 'Test PASSED:', 'Test FAILED:', pexpect.TIMEOUT], timeout=10)
        
        if index == 0:  # Found "Initial read count:"
            print("✓ readcount program started")
            output = proc.before.decode() + proc.after.decode()
            
            # Continue reading output
            index = proc.expect(['Test PASSED:', 'Test FAILED:', pexpect.TIMEOUT], timeout=10)
            output += proc.before.decode() + proc.after.decode()
            
            if index == 0:  # Test PASSED
                print("✓ Test PASSED!")
                print("Output:", output)
                return True
            elif index == 1:  # Test FAILED
                print("✗ Test FAILED!")
                print("Output:", output)
                return False
            else:  # Timeout
                print("✗ Test timed out")
                print("Output:", output)
                return False
        else:
            print("✗ readcount program failed to start")
            print("Output:", proc.before.decode() if proc.before else "No output")
            return False
            
    except pexpect.exceptions.TIMEOUT:
        print("✗ Timeout waiting for xv6 to boot")
        return False
    except pexpect.exceptions.EOF:
        print("✗ Unexpected end of file")
        return False
    finally:
        # Clean shutdown
        try:
            proc.sendcontrol('a')
            proc.send('x')
            proc.close()
        except:
            proc.kill(9)

if __name__ == "__main__":
    if test_readcount():
        print("\n✓ All tests passed!")
        sys.exit(0)
    else:
        print("\n✗ Some tests failed!")
        sys.exit(1)
