#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"
#include "kernel/fcntl.h"

#define NFORK 5
#define IO 2

int main() {
  int n, pid;
  int start_time, end_time;
  int total_waiting_time = 0;
  int total_running_time = 0;
  int process_count = 0;
  
  printf("Starting scheduler performance test with %d processes\n", NFORK);
  printf("First %d processes are IO-bound, rest are CPU-bound\n", IO);
  
  for (n = 0; n < NFORK; n++) {
    start_time = uptime();
    pid = fork();
    if (pid < 0) {
      printf("Fork failed for process %d\n", n);
      break;
    }
    if (pid == 0) {
      int process_start = uptime();
      printf("Process %d (PID: %d) started at time %d\n", n, getpid(), process_start);
      
      if (n < IO) {
        printf("Process %d: IO-bound task starting\n", n);
        sleep(50); // IO-bound process
        printf("Process %d: IO-bound task completed\n", n);
      } else {
        printf("Process %d: CPU-bound task starting\n", n);
        for (volatile int i = 0; i < 100000000; i++) {} // CPU-bound process
        printf("Process %d: CPU-bound task completed\n", n);
      }
      
      int process_end = uptime();
      printf("Process %d (PID: %d) finished at time %d, runtime: %d ticks\n", 
             n, getpid(), process_end, process_end - process_start);
      exit(0);
    } else {
      // Parent process - record creation time
      printf("Created process %d with PID %d at time %d\n", n, pid, start_time);
    }
  }
  
  // Wait for all children and collect timing information
  for (n = 0; n < NFORK; n++) {
    int wait_start = uptime();
    int child_pid = wait(0);
    int wait_end = uptime();
    if (child_pid > 0) {
      process_count++;
      int waiting_time = wait_end - wait_start;
      total_waiting_time += waiting_time;
      printf("Child PID %d finished, parent waited %d ticks\n", child_pid, waiting_time);
    }
  }
  
  // Calculate and print averages
  if (process_count > 0) {
    printf("\n=== PERFORMANCE SUMMARY ===\n");
    printf("Total processes: %d\n", process_count);
    printf("Total waiting time: %d ticks\n", total_waiting_time);
    printf("Average waiting time: %d ticks\n", total_waiting_time / process_count);
    printf("Test completed at time: %d\n", uptime());
  }
  
  exit(0);
}
