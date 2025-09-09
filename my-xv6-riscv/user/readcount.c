#include "kernel/types.h"
#include "kernel/fcntl.h"
#include "user/user.h"

int
main(int argc, char *argv[])
{
  int initial_count, final_count, fd, i;
  char buf[100];
  int bytes_read;
  char test_data[100];

  // Get initial read count
  initial_count = getreadcount();
  printf("Initial read count: %d\n", initial_count);

  // Create a test file to read from
  fd = open("testfile", O_CREATE | O_WRONLY);
  if(fd < 0) {
    printf("Failed to create test file\n");
    exit(1);
  }

  // Write some data to the file
  for(i = 0; i < 100; i++) {
    test_data[i] = 'A' + (i % 26);
  }
  
  if(write(fd, test_data, 100) != 100) {
    printf("Failed to write test data\n");
    exit(1);
  }
  close(fd);

  // Now open the file for reading
  fd = open("testfile", O_RDONLY);
  if(fd < 0) {
    printf("Failed to open test file for reading\n");
    exit(1);
  }

  // Read 100 bytes from the file
  bytes_read = read(fd, buf, 100);
  if(bytes_read != 100) {
    printf("Failed to read 100 bytes, got %d\n", bytes_read);
    exit(1);
  }
  
  close(fd);

  // Get final read count
  final_count = getreadcount();
  printf("Final read count: %d\n", final_count);

  // Verify the increase
  int expected_increase = 100;
  int actual_increase = final_count - initial_count;
  
  printf("Expected increase: %d\n", expected_increase);
  printf("Actual increase: %d\n", actual_increase);

  if(actual_increase >= expected_increase) {
    printf("Test PASSED: Read count increased by at least %d bytes\n", expected_increase);
  } else {
    printf("Test FAILED: Read count increased by only %d bytes\n", actual_increase);
  }

  // Clean up test file
  unlink("testfile");

  exit(0);
}
