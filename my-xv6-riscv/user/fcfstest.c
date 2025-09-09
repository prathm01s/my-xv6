#include "kernel/types.h"
#include "kernel/fcntl.h"
#include "user/user.h"

int
main(int argc, char *argv[])
{
  int pid1, pid2, pid3;
  int status;

  printf("Testing FCFS Scheduler\n");
  printf("Creating multiple processes...\n");

  pid1 = fork();
  if(pid1 == 0) {
    // Child 1
    printf("Process 1 (PID %d) started\n", getpid());
    for(int i = 0; i < 100000; i++) {
      // Simulate some work
      if(i % 20000 == 0) {
        printf("Process 1: iteration %d\n", i);
      }
    }
    printf("Process 1 (PID %d) finished\n", getpid());
    exit(0);
  }

  pid2 = fork();
  if(pid2 == 0) {
    // Child 2
    printf("Process 2 (PID %d) started\n", getpid());
    for(int i = 0; i < 100000; i++) {
      // Simulate some work
      if(i % 20000 == 0) {
        printf("Process 2: iteration %d\n", i);
      }
    }
    printf("Process 2 (PID %d) finished\n", getpid());
    exit(0);
  }

  pid3 = fork();
  if(pid3 == 0) {
    // Child 3
    printf("Process 3 (PID %d) started\n", getpid());
    for(int i = 0; i < 100000; i++) {
      // Simulate some work
      if(i % 20000 == 0) {
        printf("Process 3: iteration %d\n", i);
      }
    }
    printf("Process 3 (PID %d) finished\n", getpid());
    exit(0);
  }

  // Parent process - wait for all children
  printf("Parent waiting for children to complete...\n");
  
  wait(&status);
  wait(&status);
  wait(&status);

  printf("All processes completed\n");
  printf("Press Ctrl-P to see process dump\n");
  
  exit(0);
}
